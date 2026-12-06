import Foundation
import JavaScriptCore
import XCTest
@testable import MyGoMusicCore

final class PluginTypeScriptImportTests: XCTestCase {
    func testTypeScriptEntryAndDependencyRebuildOldCache() throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: root) }
        let entry = root.appendingPathComponent("main.ts"), cache = root.appendingPathComponent("cache.json")
        try """
        export type Ref = { value: number } | { fallback: number };
        function read(x: { value: number }): number;
        function read(x: { fallback: number }): number;
        function read(x: Ref): number { return 'value' in x ? x.value : x.fallback; }
        export const result = read({ value: 19 }) + read({ fallback: 23 });
        """.write(to: root.appendingPathComponent("dep.ts"), atomically: true, encoding: .utf8)
        try "import { result as value } from './dep.ts';\nexport function account() { return value; }".write(to: entry, atomically: true, encoding: .utf8)
        _ = try PluginModuleTranspiler.bundleEntryCached(entryURL: entry, pluginDir: root, cacheFileURL: cache)
        var old = try XCTUnwrap(JSONSerialization.jsonObject(with: Data(contentsOf: cache)) as? [String: Any]); old["version"] = 5
        old["module"] = ["code": "throw Error('旧缓存')", "exports": ["account"]] as [String: Any]
        try JSONSerialization.data(withJSONObject: old).write(to: cache)
        let bundle = try PluginModuleTranspiler.bundleEntryCached(entryURL: entry, pluginDir: root, cacheFileURL: cache)
        let js = try XCTUnwrap(JSContext()); js.evaluateScript(bundle.code)
        XCTAssertNil(js.exception); XCTAssertTrue(bundle.exports.contains("account")); XCTAssertEqual(js.evaluateScript("__exports.account()")?.toInt32(), 42); XCTAssertNil(js.exception)
    }

    func testInvalidTypeScriptDoesNotInstallOrPopulateCache() throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: root) }
        let entry = root.appendingPathComponent("main.ts"), cache = root.appendingPathComponent("cache.json")
        try "export function account(: { return 0;".write(to: entry, atomically: true, encoding: .utf8)
        XCTAssertThrowsError(try PluginModuleTranspiler.bundleEntryCached(entryURL: entry, pluginDir: root, cacheFileURL: cache))
        XCTAssertFalse(FileManager.default.fileExists(atPath: cache.path))
    }
}
