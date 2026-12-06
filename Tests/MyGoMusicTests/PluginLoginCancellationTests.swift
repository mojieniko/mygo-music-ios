import Foundation
import XCTest
@testable import MyGoMusicCore

final class PluginLoginCancellationTests: XCTestCase {
    @MainActor func testCancelledLoginCannotChangeStorageOrInterruptPlayback() async throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: root) }
        let id = "login-isolation", dir = root.appendingPathComponent("plugins/\(id)")
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        try "{\"id\":\"\(id)\",\"name\":\"离线样例\",\"main\":\"index.js\"}".write(to: dir.appendingPathComponent("plugin.json"), atomically: true, encoding: .utf8)
        try #"""
        let memory = null;
        const wait = ms => new Promise(resolve=>setTimeout(resolve,ms));
        export function account(){ const id = memory || host.storage.get('auth'); return id ? {id,name:id} : null; }
        export function suggest({query}){
            if(query==='logout')return [host.storage.get('logout')||'-'];
            if(query==='seed'){host.storage.set('auth','existing');host.storage.set('marker','keep');}
            return [host.storage.get('auth')||'-',host.storage.get('marker')||'-',host.storage.get('audio')||'-',memory||'-'];
        }
        export async function stream(){host.storage.set('audio','started');await wait(240);host.storage.set('audio','finished');return {url:'https://example.invalid/fixture'};}
        export async function signOut(){host.storage.set('logout','started');await wait(120);memory=null;host.storage.remove('auth');}
        export async function signIn(){
            const mode=host.setting('mode');
            if (mode==='old') {
                host.storage.set('auth','pending'); host.storage.remove('marker'); memory='old';
                host.signInPrompt({text:'码',qr:'old'});await wait(500);
                host.signInPrompt({text:'旧提示',qr:'old'});host.storage.set('auth','old');return account();
            }
            if(mode==='bad'){host.storage.set('auth','bad');throw new Error('ordinary failure');}
            memory='new-memory';host.storage.set('auth','new-disk');host.storage.remove('marker');return account();
        }
        """#.write(to: dir.appendingPathComponent("index.js"), atomically: true, encoding: .utf8)
        let app = AppModel(baseDataDir: root), src = try XCTUnwrap(app.source(forID: id))
        _ = try await src.suggest(query: "seed"); try src.setSetting("mode", value: "old")
        let play = Task { try await src.stream(id: "track", quality: "") }
        let old = Task { await app.signIn(toSourceID: id) }
        for _ in 0..<200 where app.activeSignInPrompt?.qr == nil { try await Task.sleep(nanoseconds: 10_000_000) }
        let before = try await src.suggest(query: "peek")
        XCTAssertEqual(app.activeSignInPrompt?.qr, "old"); XCTAssertEqual(before[0...1], ["existing", "keep"])
        app.dismissSignInSheet(); try src.setSetting("mode", value: "bad"); await app.signIn(toSourceID: id)
        XCTAssertTrue(app.signInError?.contains("ordinary failure") == true)
        let afterError = try await src.account(); XCTAssertEqual(afterError?.id, "existing")
        app.dismissSignInSheet(); try src.setSetting("mode", value: "new"); await app.signIn(toSourceID: id)
        _ = try await play.value; await old.value; try await Task.sleep(nanoseconds: 520_000_000)
        let after = try await src.suggest(query: "peek"), active = try await src.account()
        XCTAssertEqual(after, ["new-disk", "-", "finished", "new-memory"]); XCTAssertEqual(active?.id,"new-memory")
        XCTAssertEqual(app.accountsBySource[id]?.id, "new-memory"); XCTAssertNil(app.signInError); XCTAssertFalse(app.isSignInSheetPresented)
        let reopened = AppModel(baseDataDir: root); let restored = try await reopened.source(forID: id)?.account()
        XCTAssertEqual(restored?.id, "new-disk")
        let logout = Task { await app.signOut(ofSourceID: id) }
        var started = false
        for _ in 0..<100 {
            if try await src.suggest(query: "logout") == ["started"] { started = true; break }
            try await Task.sleep(nanoseconds: 5_000_000)
        }
        XCTAssertTrue(started)
        await app.signIn(toSourceID: id); await logout.value
        let final = try await src.suggest(query: "peek")
        XCTAssertEqual(final[0], "new-disk"); XCTAssertEqual(app.accountsBySource[id]?.id, "new-memory")
    }
}
