import CommonCrypto
import Foundation
import Security

/// Accounts are local to this installation. Each one owns a separate SwiftData store.
nonisolated struct StudioAccount: Codable, Sendable, Equatable {
    let id: UUID
    let email: String
    let name: String

    var defaults: UserDefaults? { UserDefaults(suiteName: "Spectrum.Profile." + id.uuidString) }
    var coverURL: URL { URL.applicationSupportDirectory.appending(path: id.uuidString + ".jpg") }
}

nonisolated struct LocalAccounts: Sendable {
    enum Issue: LocalizedError {
        case invalidEmail, missingName, passwordLength, duplicate, credentials, unavailable
        var errorDescription: String? {
            switch self {
            case .invalidEmail: "Enter a valid email address."
            case .missingName: "Enter your name."
            case .passwordLength: "Use at least 8 characters for your password."
            case .duplicate: "This email already has an account on this device. Try logging in."
            case .credentials: "Check your email and password for this device."
            case .unavailable: "Couldn’t access your account. Unlock your device and try again."
            }
        }
    }

    private struct Record: Codable {
        let account: StudioAccount
        let salt: Data
        let verifier: Data
        let rounds: UInt32
    }

    let service: String
    init(service: String = "Spectrum.LocalAccounts.v1") { self.service = service }

    private func query(_ email: String) -> [String: Any] {
        [
            kSecClass as String: kSecClassGenericPassword, kSecAttrService as String: service,
            kSecAttrAccount as String: email,
        ]
    }

    private func derive(_ password: String, salt: Data, rounds: UInt32) throws -> Data {
        var result = Data(count: 32)
        let status = result.withUnsafeMutableBytes { output in
            salt.withUnsafeBytes { source in
                password.withCString { text in
                    CCKeyDerivationPBKDF(
                        CCPBKDFAlgorithm(kCCPBKDF2), text, password.utf8.count,
                        source.bindMemory(to: UInt8.self).baseAddress, salt.count,
                        CCPseudoRandomAlgorithm(kCCPRFHmacAlgSHA256), rounds,
                        output.bindMemory(to: UInt8.self).baseAddress, 32)
                }
            }
        }
        guard status == kCCSuccess else { throw Issue.unavailable }
        return result
    }

    func authenticate(email: String, password: String, registrationName: String? = nil)
        throws -> StudioAccount
    {
        let address = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard address.count <= 254, address.wholeMatch(of: /[^\s@]+@[^\s@.]+(?:\.[^\s@.]+)+/) != nil else {
            throw Issue.invalidEmail
        }
        var request = query(address)
        if let registrationName {
            let name = registrationName.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !name.isEmpty else { throw Issue.missingName }
            guard password.count >= 8 else { throw Issue.passwordLength }
            var bytes = [UInt8](repeating: 0, count: 16)
            guard SecRandomCopyBytes(kSecRandomDefault, 16, &bytes) == errSecSuccess else {
                throw Issue.unavailable
            }
            let account = StudioAccount(id: UUID(), email: address, name: name)
            let salt = Data(bytes)
            let rounds: UInt32 = 600_000
            let record = Record(
                account: account, salt: salt, verifier: try derive(password, salt: salt, rounds: rounds),
                rounds: rounds)
            request[kSecAttrAccessible as String] = kSecAttrAccessibleWhenUnlockedThisDeviceOnly
            request[kSecValueData as String] = try JSONEncoder().encode(record)
            let status = SecItemAdd(request as CFDictionary, nil)
            if status == errSecDuplicateItem { throw Issue.duplicate }
            guard status == errSecSuccess else { throw Issue.unavailable }
            return account
        }
        request[kSecReturnData as String] = true
        var value: CFTypeRef?
        let status = SecItemCopyMatching(request as CFDictionary, &value)
        if status == errSecItemNotFound { throw Issue.credentials }
        guard status == errSecSuccess, let data = value as? Data,
            let record = try? JSONDecoder().decode(Record.self, from: data)
        else { throw Issue.unavailable }
        let check = try derive(password, salt: record.salt, rounds: record.rounds)
        guard check.count == record.verifier.count,
            zip(check, record.verifier).reduce(UInt8(0), { $0 | ($1.0 ^ $1.1) }) == 0
        else { throw Issue.credentials }
        return record.account
    }
}
