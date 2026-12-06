import Foundation
import JavaScriptCore
import XCTest
@testable import MyGoMusicCore

final class PluginLoginCompatibilityTests: XCTestCase {
    func testLoginExportSurvivesAllJSLineTerminatorsAndOldCache() throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: root) }
        for (name, separator) in [("LF", "\n"), ("CRLF", "\r\n"), ("CR", "\r"), ("LS", "\u{2028}"), ("PS", "\u{2029}")] {
            let dir = root.appendingPathComponent(name)
            try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
            let entry = dir.appendingPathComponent("index.js"), cache = dir.appendingPathComponent("bundle.json")
            let js = ["// export function hidden(){}", "export function signIn(){return 42;}"].joined(separator: separator)
            try js.write(to: entry, atomically: true, encoding: .utf8)
            for pass in ["冷启动", "已有旧缓存", "热启动"] {
                if pass == "已有旧缓存" {
                    var old = try XCTUnwrap(JSONSerialization.jsonObject(with: Data(contentsOf: cache)) as? [String: Any])
                    old["version"] = 4
                    old["module"] = ["code": "throw Error('旧缓存');", "exports": []] as [String: Any]
                    try JSONSerialization.data(withJSONObject: old).write(to: cache)
                }
                let module = try PluginModuleTranspiler.bundleEntryCached(entryURL: entry, pluginDir: dir, cacheFileURL: cache)
                let ctx = try XCTUnwrap(JSContext())
                XCTAssertEqual(module.exports, ["signIn"], "\(name) \(pass)")
                ctx.evaluateScript(module.code)
                XCTAssertNil(ctx.exception, "\(name) \(pass)")
                XCTAssertEqual(ctx.evaluateScript("globalThis.__exports.signIn()")?.toInt32(), 42, "\(name) \(pass)")
                XCTAssertNil(ctx.exception, "\(name) \(pass)")
            }
        }
    }

    func testPluginReadsBufferedFetchBodyWithoutReplayOrSecondRequest() async throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: root) }
        let dir = root.appendingPathComponent("plugin")
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        try #"{"id":"reader-test","main":"index.js","playback":"stream"}"#.write(to: dir.appendingPathComponent("plugin.json"), atomically: true, encoding: .utf8)
        let js = #"""
        export async function suggest() {
            let calls = 0;
            const raw = {status:200, text:'{"label":"汽水🎵"}'};
            // 仅替换固定响应，不依赖 DNS、账号或平台服务。
            globalThis.__nativeFetch = (_, url, opts, resolve) => { calls++; resolve({...raw, url}); };
            const url = 'https://example.invalid/login';
            const res = await fetch(url), clone = res.clone(), reader = res.body.getReader();
            const result = [];
            if (res.body.locked && !res.bodyUsed) result.push('locked');
            try { await res.text(); } catch(e) { if (e instanceof TypeError) result.push('mixed'); }
            const decoder = new TextDecoder(), chunk = await reader.read();
            const json = decoder.decode(chunk.value, {stream:true}) + decoder.decode();
            if (res.bodyUsed && !chunk.done && (await reader.read()).done) result.push(JSON.parse(json).label);
            reader.releaseLock();
            try { await reader.read(); } catch(e) { if (e instanceof TypeError) result.push('released'); }
            if ((await res.body.getReader().read()).done) result.push('no-replay');
            if ((await clone.json()).label === '汽水🎵' && calls === 1) result.push('independent-clone');
            raw.base64 = 'AP+A'; raw.text = '';
            const binary = await fetch(url), bytes = (await binary.body.getReader().read()).value;
            result.push(Array.from(bytes).join(','));
            const cancelled = await fetch(url); await cancelled.body.cancel();
            if ((await cancelled.body.getReader().read()).done) result.push('cancelled');
            for (const [method, status] of [['HEAD',200], ['GET',204], ['GET',205], ['GET',304]]) {
                raw.status = status;
                const empty = await fetch(url, {method});
                if (empty.body === null && !(await empty.bytes()).length && !empty.bodyUsed) result.push(method + status);
            }
            return result;
        }
        """#
        try js.write(to: dir.appendingPathComponent("index.js"), atomically: true, encoding: .utf8)
        let src = try JSPluginSource(pluginDir: dir, dataRootDir: root.appendingPathComponent("data"))
        let actual = try await src.suggest(query: "")
        XCTAssertEqual(actual, ["locked", "mixed", "汽水🎵", "released", "no-replay", "independent-clone", "0,255,128", "cancelled", "HEAD200", "GET204", "GET205", "GET304"])
    }
}
