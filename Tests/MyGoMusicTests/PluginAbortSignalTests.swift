import Foundation
import XCTest
@testable import MyGoMusicCore

final class PluginAbortSignalTests: XCTestCase {
    func testCombinedSignalInPluginFetch() async throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: root) }
        let dir = root.appendingPathComponent("plugin")
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        try #"{"id":"abort-test","main":"index.js","playback":"stream"}"#.write(to: dir.appendingPathComponent("plugin.json"), atomically: true, encoding: .utf8)
        let js = #"""
        export async function suggest() {
            const out = [], a = new AbortController(), b = new AbortController();
            const left = AbortSignal.any([a.signal, b.signal, a.signal]);
            const right = AbortSignal.any(new Set([left, a.signal]));
            const none = AbortSignal.any([]), reason = {tag:'first'};
            let events = [];
            a.signal.onabort = () => { if (right.reason === reason && left.aborted) events.push('root'); b.abort('second'); };
            left.addEventListener('abort', () => events.push('left'));
            right.onabort = () => events.push('right');
            a.abort(reason); b.abort(); a.abort();
            if (!none.aborted && left.reason === reason && right.reason === reason) out.push(events.join(','));
            const first = AbortSignal.abort(null), next = AbortSignal.abort(false);
            if (AbortSignal.any([next, first]).reason === false) out.push('order');
            try { AbortSignal.any([first, {}]); } catch(e) { if (e instanceof TypeError) out.push('invalid-member'); }
            try { AbortSignal.any({length:0}); } catch(e) { if (e instanceof TypeError) out.push('invalid-input'); }
            const url = 'https://example.invalid/login';
            let requests = 0, cancelled = 0;
            globalThis.__nativeFetch = () => { requests++; };
            globalThis.__nativeAbortFetch = () => { cancelled++; };
            try { await fetch(url, {signal:AbortSignal.any([first])}); } catch(e) { if (e === null && !requests) out.push('before'); }
            try { next.throwIfAborted(); } catch(e) { if (e === false) out.push('throw-reason'); }
            const c = new AbortController(), d = new AbortController();
            const inFlight = fetch(url, {signal:AbortSignal.any([c.signal, d.signal])});
            c.abort(0); d.abort();
            try { await inFlight; } catch(e) { if (e === 0 && requests === 1 && cancelled === 1) out.push('during'); }
            const expired = AbortSignal.any([AbortSignal.timeout(1), new AbortController().signal]);
            await new Promise(resolve => expired.addEventListener('abort', resolve, {once:true}));
            if (expired.reason.name === 'TimeoutError') out.push('timeout');
            return out;
        }
        """#
        try js.write(to: dir.appendingPathComponent("index.js"), atomically: true, encoding: .utf8)
        let src = try JSPluginSource(pluginDir: dir, dataRootDir: root.appendingPathComponent("data"))
        let actual = try await src.suggest(query: "")
        XCTAssertEqual(actual, ["root,left,right", "order", "invalid-member", "invalid-input", "before", "throw-reason", "during", "timeout"])
    }
}
