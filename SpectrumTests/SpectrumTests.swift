import Security
import SwiftData
import UIKit
import XCTest

@testable import Spectrum

final class SpectrumTests: XCTestCase {
    @MainActor func testProfilePhotoStorage() throws {
        let url = URL.temporaryDirectory.appending(path: UUID().uuidString + ".jpg")
        let storage = CoverStorage(url: url)
        let sample = UIGraphicsImageRenderer(size: CGSize(width: 160, height: 60)).image { context in
            UIColor.purple.setFill()
            context.fill(CGRect(x: 0, y: 0, width: 160, height: 60))
        }
        let data = try XCTUnwrap(sample.pngData())
        let thumbnail = try XCTUnwrap(PhotoColorExtractor.thumbnail(data))
        try storage.save(UIImage(cgImage: thumbnail))
        let stored = try XCTUnwrap(CoverStorage(url: url).load())
        XCTAssertEqual(stored.cgImage?.width, thumbnail.width)
        try storage.save(nil)
        XCTAssertFalse(FileManager.default.fileExists(atPath: url.path))
    }

    func testLocalAccounts() throws {
        let service = "SpectrumTests." + UUID().uuidString
        let store = LocalAccounts(service: service)
        defer {
            SecItemDelete(
                [kSecClass as String: kSecClassGenericPassword, kSecAttrService as String: service] as CFDictionary
            )
        }
        let address = "person@example.com"
        let password = UUID().uuidString
        XCTAssertThrowsError(try store.authenticate(email: "invalid", password: password))
        XCTAssertThrowsError(
            try store.authenticate(
                email: address, password: "short", registrationName: "Alex"))
        let account = try store.authenticate(
            email: address, password: password, registrationName: "Alex")
        XCTAssertThrowsError(
            try store.authenticate(
                email: address, password: password, registrationName: "Alex"))
        XCTAssertThrowsError(try store.authenticate(email: address, password: "incorrect"))
        XCTAssertEqual(try store.authenticate(email: " PERSON@example.com ", password: password), account)
    }

    @MainActor func testWorkspaceSeparation() throws {
        let one = StudioAccount(id: UUID(), email: "a@example.com", name: "One")
        let two = StudioAccount(id: UUID(), email: "b@example.com", name: "Two")
        defer {
            for account in [one, two] {
                account.defaults?.removePersistentDomain(forName: "Spectrum.Profile." + account.id.uuidString)
                let url = ModelConfiguration(account.id.uuidString, cloudKitDatabase: .none).url
                for ext in ["", "-wal", "-shm"] { try? FileManager.default.removeItem(atPath: url.path + ext) }
            }
        }
        let a = try Workspace(account: one)
        let b = try Workspace(account: two)
        XCTAssertNotEqual(a.container.configurations.first?.url, b.container.configurations.first?.url)
        XCTAssertNotEqual(one.coverURL, two.coverURL)
        XCTAssertEqual(a.defaults.string(forKey: "profileName"), "One")
        XCTAssertEqual(b.defaults.string(forKey: "profileName"), "Two")
        a.container.mainContext.insert(SpectrumPalette(name: "Private"))
        try a.container.mainContext.save()
        XCTAssertEqual(try b.container.mainContext.fetchCount(FetchDescriptor<SpectrumPalette>()), 0)
        let reopened = try Workspace(account: one)
        try withExtendedLifetime(reopened) {
            XCTAssertEqual(try reopened.container.mainContext.fetchCount(FetchDescriptor<SpectrumPalette>()), 1)
        }
    }

    func testConversions() {
        XCTAssertNil(Ink.normalized("AB#CDEF"))
        XCTAssertEqual(Ink.normalized(" #bAda55 "), "BADA55")
        XCTAssertEqual(Ink("FF0000").formatted("HSL"), "hsl(0, 100%, 50%)")
        XCTAssertEqual(Ink("00FF00").formatted("HSB"), "120°, 100%, 100%")
        for n in stride(from: 0, through: 0xFFFFFF, by: 7919) {
            let ink = Ink(String(format: "%06X", n))
            let (h, s, v) = ink.hsb
            XCTAssertEqual(Ink(hue: h, saturation: s, brightness: v).hex, ink.hex)
        }
    }
    func testContrastAndHarmonies() {
        XCTAssertEqual(Ink("FFFFFF").contrast(Ink("000000")), 21, accuracy: 0.00001)
        XCTAssertEqual(Ink("808080").contrast(Ink("808080")), 1)
        XCTAssertLessThan(Ink("777777").contrast(Ink("FFFFFF")), 4.5)
        XCTAssertGreaterThan(Ink("767676").contrast(Ink("FFFFFF")), 4.5)
        let red = Ink("FF0000")
        XCTAssertEqual(Harmony.complementary.colors(red), ["FF0000", "00FFFF"])
        XCTAssertEqual(Harmony.triadic.colors(red), ["FF0000", "00FF00", "0000FF"])
        XCTAssertEqual(Harmony.tetradic.colors(red), ["FF0000", "FFFF00", "00FFFF", "0000FF"])
        for mode in Harmony.allCases { XCTAssertEqual(mode.colors(Ink("2F4587")).first, "2F4587") }
    }
    @MainActor func testExtractionAndSwatchRendering() throws {
        let colors = ["FF0000", "00FF00", "0000FF", "FFFFFF", "000000"]
        let stripes = UIGraphicsImageRenderer(size: CGSize(width: 500, height: 100)).image { context in
            for (i, hex) in colors.enumerated() {
                let c = Ink(hex)
                UIColor(red: c.r, green: c.g, blue: c.b, alpha: 1).setFill()
                context.fill(CGRect(x: i * 100, y: 0, width: 100, height: 100))
            }
        }
        let image = try XCTUnwrap(PhotoColorExtractor.thumbnail(try XCTUnwrap(stripes.pngData())))
        let extracted = PhotoColorExtractor.extract(image)
        XCTAssertEqual(extracted.count, 5)
        for hex in colors {
            let target = Ink(hex)
            XCTAssertTrue(
                extracted.contains { color in
                    zip(Ink(color).bytes, target.bytes).allSatisfy { abs($0 - $1) < 12 }
                }, "\(hex) in \(extracted)")
        }
        XCTAssertEqual(KMeans.dominant([]), [])
        XCTAssertEqual(KMeans.dominant([.zero, .zero]), ["000000"])
        let sheet = SwatchSheetRenderer.render(name: "Sample", colors: colors)
        XCTAssertEqual(sheet.size.width, 960)
        XCTAssertNotNil(UIImage(data: try XCTUnwrap(sheet.pngData())))
    }
    func testDominantRegionsOutweighEdgeArtifacts() {
        let palette = ["FFBD91", "FFF0BB", "DF6784", "704797", "282353"]
        var samples = [KMeans.Pixel(166, 87, 136)]
        for hex in palette {
            let rgb = Ink(hex).bytes.map(Double.init)
            samples += Array(repeating: KMeans.Pixel(rgb[0], rgb[1], rgb[2]), count: 100)
        }
        // The single edge pixel joins the violet cluster. Its red channel
        // shifts from 112 to round((112 * 100 + 166) / 101) = 113.
        XCTAssertEqual(Set(KMeans.dominant(samples)), Set(["FFBD91", "FFF0BB", "DF6784", "714797", "282353"]))
    }

    func testCodeExports() throws {
        let colors = ["112233", "FFFFFF"]
        func output(_ format: PaletteFormat) throws -> String {
            try format.code(name: "One \" & two", colors: colors)
        }
        XCTAssertTrue(try output(.css).contains("--color-2: #FFFFFF;"))
        XCTAssertTrue(try output(.swift).contains("red: 17.0/255"))
        XCTAssertTrue(try XMLParser(data: Data(output(.android).utf8)).parse())
        let object = try JSONSerialization.jsonObject(with: Data(output(.json).utf8)) as? [String: Any]
        XCTAssertEqual(object?["colors"] as? [String], ["#112233", "#FFFFFF"])
        XCTAssertEqual(object?["name"] as? String, "One \" & two")
    }
    @MainActor func testStorage() throws {
        let container = try ModelContainer(
            for: SpectrumPalette.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let context = container.mainContext
        let palette = SpectrumPalette(name: "Sky", colors: ["ABCDEF"])
        palette.tagList = "Work, Blue"
        context.insert(palette)
        try context.save()
        let reader = ModelContext(container)
        let loaded = try XCTUnwrap(reader.fetch(FetchDescriptor<SpectrumPalette>()).first)
        XCTAssertTrue(loaded.matches("#abcdef"))
        XCTAssertTrue(loaded.matches("blue"))
        XCTAssertEqual(loaded.tags, ["Work", "Blue"])
        reader.delete(loaded)
        try reader.save()
        XCTAssertEqual(try reader.fetchCount(FetchDescriptor<SpectrumPalette>()), 0)
    }
}
