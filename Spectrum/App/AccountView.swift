import SwiftUI

struct AccountView: View {
    let enter: (StudioAccount?) throws -> Void
    @State private var signup = false
    @State private var name = ""
    @State private var email = ""
    @State private var password = ""
    @State private var reveal = false
    @State private var busy = false
    @State private var errorText: String?
    @FocusState private var focus: Field?
    private enum Field: Hashable { case name, email }
    private let accent = Color(hex: "6041CE")

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                ZStack(alignment: .leading) {
                    RibbonArt()
                    VStack(alignment: .leading, spacing: 12) {
                        Image("StudioMark").resizable().frame(width: 54, height: 54).clipShape(
                            .rect(cornerRadius: 14))
                        Text("Spectrum").font(.largeTitle.bold()).foregroundStyle(.white)
                    }.padding(24)
                }.frame(minHeight: 158).clipShape(.rect(cornerRadius: 28))
                VStack(alignment: .leading, spacing: 6) {
                    Text(signup ? "Create your account" : "Welcome back").font(.title.bold())
                    Text(
                        signup
                            ? "Start a separate palette library on this device."
                            : "Log in to your local palette library."
                    )
                    .font(.subheadline).foregroundStyle(.secondary)
                }
                VStack(alignment: .leading, spacing: 12) {
                    if signup {
                        entry("person") {
                            TextField("Name", text: $name).textContentType(.name).focused($focus, equals: .name)
                                .submitLabel(.next).onSubmit { focus = .email }
                        }
                    }
                    entry("envelope") {
                        TextField("Email", text: $email).textContentType(.username).keyboardType(.emailAddress)
                            .textInputAutocapitalization(.never).autocorrectionDisabled()
                            .focused($focus, equals: .email).submitLabel(.done)
                    }
                    entry("lock") {
                        if reveal {
                            TextField("Password", text: $password).textInputAutocapitalization(.never)
                                .autocorrectionDisabled()
                        } else {
                            SecureField("Password", text: $password).textContentType(
                                signup ? .newPassword : .password
                            ).onSubmit { submit() }
                        }
                        Button {
                            reveal.toggle()
                        } label: {
                            Image(systemName: reveal ? "eye.slash" : "eye").frame(width: 36, height: 32)
                        }.accessibilityLabel(reveal ? "Hide password" : "Show password")
                    }
                    if signup {
                        Text(
                            "Use at least 8 characters. Accounts stay on this device. There’s no email recovery or cloud sync."
                        )
                        .font(.footnote).foregroundStyle(.secondary)
                    }
                    if let errorText {
                        Text(errorText).font(.callout).foregroundStyle(.red).accessibilityIdentifier(
                            "account.error")
                    }
                    Button(action: submit) {
                        HStack {
                            if busy { ProgressView().tint(.white) }
                            Text(signup ? "Sign up" : "Log in")
                            if !busy { Image(systemName: "arrow.right") }
                        }.studioAction()
                    }.buttonStyle(.borderedProminent).tint(accent).accessibilityIdentifier("account.submit")
                }
                VStack(spacing: 12) {
                    Button {
                        focus = nil
                        signup.toggle()
                        password = ""
                        reveal = false
                        errorText = nil
                    } label: {
                        Text(signup ? "Already have an account? Log in" : "New to Spectrum? Sign up")
                            .font(.subheadline.bold()).frame(minHeight: 44)
                    }.accessibilityIdentifier("account.switch")
                    Divider()
                    Button("Continue as guest") {
                        do { try enter(nil) } catch { errorText = error.localizedDescription }
                    }.font(.headline).frame(minHeight: 44)
                    Text("Your existing palettes are in the guest library.")
                        .font(.footnote).foregroundStyle(.secondary).multilineTextAlignment(.center)
                }.frame(maxWidth: .infinity)
            }.disabled(busy).frame(maxWidth: 480).padding(22).frame(maxWidth: .infinity)
        }
        .scrollDismissesKeyboard(.interactively)
        .background(Color(uiColor: .systemGroupedBackground))
    }

    private func entry<Content: View>(_ symbol: String, @ViewBuilder field: () -> Content) -> some View {
        HStack(spacing: 14) {
            Image(systemName: symbol).foregroundStyle(.secondary).frame(width: 22)
            field().frame(minHeight: 28)
        }.studioCard(14)
    }

    private func submit() {
        guard !busy else { return }
        focus = nil
        busy = true
        errorText = nil
        let input = (email, password, signup ? name : nil)
        let testing = ProcessInfo.processInfo.arguments.contains("-spectrumUITesting")
        Task {
            defer { busy = false }
            do {
                let account = try await Task.detached(priority: .userInitiated) {
                    let store = testing ? LocalAccounts(service: "Spectrum.UIAutomation") : LocalAccounts()
                    return try store.authenticate(
                        email: input.0, password: input.1, registrationName: input.2)
                }.value
                try enter(account)
            } catch {
                errorText = error.localizedDescription
            }
        }
    }
}
