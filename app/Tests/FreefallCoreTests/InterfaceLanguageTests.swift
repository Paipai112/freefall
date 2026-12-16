import Foundation
import Testing
@testable import FreefallCore

@Suite struct InterfaceLanguageTests {
    @Test func manualChoiceOverridesSystem() {
        #expect(InterfaceLanguage.resolve("en", preferred: ["zh-Hans-CN"]) == "en")
        #expect(InterfaceLanguage.resolve("zh-Hans", preferred: ["en-US"]) == "zh-Hans")
        #expect(InterfaceLanguage.resolve("system", preferred: ["zh-Hans-CN"]) == "zh-Hans")
        #expect(InterfaceLanguage.resolve("system", preferred: ["fr-FR"]) == "en")
    }

    @Test func chineseTablePreservesFormatArguments() throws {
        let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
            .deletingLastPathComponent().deletingLastPathComponent()
        let url = root.appendingPathComponent("Resources/zh-Hans.lproj/Localizable.strings")
        let plist = try PropertyListSerialization.propertyList(from: Data(contentsOf: url), format: nil)
        let table = try #require(plist as? [String: String])
        #expect(table["Interface language"] == "界面语言")
        #expect(table["Settings"] == "设置")
        func tokens(_ text: String) -> [String] {
            let normalized = text.replacingOccurrences(of: "%[0-9]+\\$", with: "%", options: .regularExpression)
            return normalized.matches(of: #/%(?:@|%|\.[0-9]+f)/#).map { String($0.output) }.sorted()
        }
        for (key, value) in table {
            #expect(!value.isEmpty)
            #expect(tokens(key) == tokens(value), "Format mismatch for \(key)")
        }
    }
}
