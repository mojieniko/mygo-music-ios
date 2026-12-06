import Foundation
import XCTest
@testable import MyGoMusicCore

final class PluginWebHandoffTests: XCTestCase {
    @MainActor func testWebSignInReplacesPromptAndCanRetryAfterDismissal() async throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: root) }
        let id = "web-handoff-fixture"
        let dir = root.appendingPathComponent("plugins/\(id)")
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        try """
        {"id":"\(id)","name":"离线网页登录","main":"index.js","permissions":{"network":["example.invalid"]}}
        """.write(to: dir.appendingPathComponent("plugin.json"), atomically: true, encoding: .utf8)
        try #"""
        export async function signIn() {
            host.signInPrompt({text:'准备打开网页'});
            await host.webSignIn({url:'https://example.invalid/', cookiesOf:'https://example.invalid/', until:['fixture']});
            return {id:'local', name:'离线测试'};
        }
        """#.write(to: dir.appendingPathComponent("index.js"), atomically: true, encoding: .utf8)
        let app = AppModel(baseDataDir: root)
        var obsoleteID: String?
        for cancel in [true, false] {
            let login = Task { await app.signIn(toSourceID: id) }
            for _ in 0..<200 where app.activeWebSignInRequest == nil { try await Task.sleep(nanoseconds: 10_000_000) }
            guard app.activeWebSignInRequest != nil else { return XCTFail("未收到网页请求") }
            XCTAssertNil(app.activeSignInPrompt)
            XCTAssertFalse(app.isSignInSheetPresented)
            let requestID = try XCTUnwrap(app.activeWebSignInRequest?.id)
            if cancel {
                obsoleteID = requestID
                app.dismissSignInSheet()
            } else {
                let old = try XCTUnwrap(obsoleteID)
                XCTAssertNotEqual(old, requestID)
                app.completeWebSignIn(cookieHeader: "fixture=old", requestID: old)
                app.cancelWebSignIn(requestID: old)
                XCTAssertEqual(app.activeWebSignInRequest?.id, requestID)
                app.completeWebSignIn(cookieHeader: "fixture=local", requestID: requestID)
            }
            await login.value
            XCTAssertNil(app.activeWebSignInRequest)
            XCTAssertNil(app.signInError)
            XCTAssertFalse(app.isSigningIn)
            XCTAssertFalse(app.isSignInSheetPresented)
            XCTAssertEqual(app.accountsBySource[id]?.id, cancel ? nil : "local")
        }
    }
}
