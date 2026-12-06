import Combine
import Foundation
import XCTest
@testable import MyGoMusicCore

final class StartupHomeTests: XCTestCase {
    @MainActor private func checkSlowAccount(switchBeforeReply: Bool) async throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: root) }
        let dir = root.appendingPathComponent("plugins/slow-account")
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        try #"{"source":"slow-account"}"#.write(to: root.appendingPathComponent("settings.json"), atomically: true, encoding: .utf8)
        try #"{"id":"slow-account","main":"index.js"}"#.write(to: dir.appendingPathComponent("plugin.json"), atomically: true, encoding: .utf8)
        try """
        let release, calls = 0;
        const gate = new Promise(done => { release = done; });
        export function home() { return {title: '首批歌单', sections: []}; }
        export async function account() { calls++; await gate; return {id: 'fixture', name: '测试账号'}; }
        export function suggest() { release(); return [String(calls)]; }
        """.write(to: dir.appendingPathComponent("index.js"), atomically: true, encoding: .utf8)

        let app = AppModel(baseDataDir: root, deferHeavyStartup: true)
        let ready = expectation(description: "账号挂起时首页已完成加载")
        let observation = app.$isLoadingHome.filter { !$0 }.first().sink { _ in ready.fulfill() }
        await fulfillment(of: [ready], timeout: 5)
        observation.cancel()
        XCTAssertEqual(app.homeBrowse?.title, "首批歌单")
        XCTAssertNil(app.currentAccount)

        let src = try XCTUnwrap(app.source(forID: "slow-account"))
        if switchBeforeReply { app.switchSource(to: LocalMusicSource.sourceID) }
        _ = try await src.suggest(query: "release")
        await app.waitUntilStartupReady()
        let count = try await src.suggest(query: "count")
        XCTAssertEqual(count, ["1"], "启动不应重复查询当前插件账号")
        XCTAssertEqual(app.currentAccount?.id, switchBeforeReply ? nil : "fixture")
        XCTAssertEqual(app.accountsBySource["slow-account"]?.id, switchBeforeReply ? nil : "fixture")
    }

    @MainActor func testHomePublishesBeforeAccountAndStartupReadsAccountOnce() async throws {
        try await checkSlowAccount(switchBeforeReply: false)
    }

    @MainActor func testLateStartupAccountDoesNotReplaceSwitchedSource() async throws {
        try await checkSlowAccount(switchBeforeReply: true)
    }
}
