@testable import CalendarEngine
import XCTest

private actor MemoryProviderVault: ProviderVault {
    var data: [String: [ProviderConnection]] = [:]
    func read(scope: String) -> [ProviderConnection] {
        data[scope] ?? []
    }

    func write(_ connections: [ProviderConnection], scope: String) {
        data[scope] = connections
    }
}

@MainActor
final class ProviderSessionTests: XCTestCase {
    override func setUp() {
        super.setUp()
        redirectStoreToTemp()
    }

    override func tearDown() {
        unsetenv("CC_DEMO_DATADIR")
        super.tearDown()
    }

    let token: [String: Any] = ["access_token": "synthetic", "refresh_token": "sample", "expires_in": 3600,
                                "token_type": "Bearer"]
    let profile = ["sub": "subject", "email": "tester@example.invalid"]
    let calendar: [String: Any] = ["id": "cal", "summary": "Library", "accessRole": "owner"]
    var list: ProviderFixture.Reply {
        (200, ["items": [calendar]])
    }

    var signIn: [ProviderFixture.Reply] {
        [(200, token), (200, profile), list]
    }

    let event: [String: Any] = ["id": "one", "etag": "\"1\"", "summary": "Fixture", "organizer": ["self": true],
                                "start": ["date": "2026-12-12"], "end": ["date": "2026-12-13"]]
    var visible: ProviderFixture.Reply {
        (200, ["items": [event], "nextSyncToken": "cursor"])
    }

    private func makeEngine() -> CalendarEngine {
        let engine = CalendarEngine()
        engine.year = 2026
        engine.syncMonitor.account = .connected("identity")
        engine.onExternalCalendarSnapshot = { [weak engine] snapshot in
            engine?.syncMonitor.externalSnapshots = [snapshot]
        }
        engine.onRemoveExternalCalendar = { [weak engine] id in
            engine?.syncMonitor.externalSnapshots.removeAll { $0.id == id }
        }
        return engine
    }

    private func connect(_ session: ProviderCalendarSession, replacing account: ProviderAccount? = nil) async -> Bool {
        await session.connect(.google, clientID: CalendarProvider.google.fixtureRegistration.clientID,
                              replacing: account) { url, scheme in
            let query = try XCTUnwrap(URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems)
            let state = try XCTUnwrap(query.first { $0.name == "state" }?.value)
            let redirect = try XCTUnwrap(query.first { $0.name == "redirect_uri" }?.value)
            XCTAssertTrue(redirect.hasPrefix(scheme + ":"))
            return try XCTUnwrap(URL(string: "\(redirect)?code=fixture&state=\(state)"))
        }
    }

    func testExplicitSelectionSignOutAndDisconnectedRemovalAreSeparate() async throws {
        let engine = makeEngine()
        let fixture = try ProviderFixture(signIn + [visible])
        let vault = MemoryProviderVault()
        let session = ProviderCalendarSession(engine: engine, vault: vault, transport: fixture)
        let connected = await connect(session)
        XCTAssertTrue(connected)
        XCTAssertTrue(engine.externalSnapshots.isEmpty)
        let source = try XCTUnwrap(session.accounts.first?.calendars.first)
        await session.select(source)
        let snapshot = try XCTUnwrap(engine.externalSnapshots.first)
        XCTAssertEqual(snapshot.id, source.id)
        XCTAssertEqual(snapshot.events.count, 1)
        let id = try XCTUnwrap(snapshot.events.first?.boxID)
        XCTAssertEqual(try session.editEvent(boxID: id).draft.title, "Fixture")
        XCTAssertEqual(try session.editEvent(boxID: id + "-day2").draft.title, "Fixture")
        XCTAssertThrowsError(try session.editEvent(boxID: String(id.dropLast())))
        XCTAssertEqual(engine.importedProvenance(id + "-year2026")?.label, "Google Calendar")
        try await session.signOut(XCTUnwrap(session.accounts.first))
        XCTAssertTrue(session.accounts.isEmpty)
        XCTAssertEqual(engine.externalSnapshots, [snapshot])
        XCTAssertThrowsError(try session.editEvent(boxID: id))
        try await session.remove(calendarID: source.id, context: XCTUnwrap(session.contextID))
        XCTAssertTrue(engine.externalSnapshots.isEmpty)
        let requests = await fixture.calls
        XCTAssertEqual(requests.count, 4)
        let stored = await vault.data.values.flatMap { $0 }
        XCTAssertTrue(stored.isEmpty)
    }

    func testFailedPullRetainsLastGoodResultAndRelaunchRestoresSelectionFromVault() async throws {
        let engine = makeEngine()
        let vault = MemoryProviderVault()
        var rotated = token
        rotated["refresh_token"] = "rotated"
        let fixture = try ProviderFixture(signIn + [
            visible,
            list,
            (401, [:]),
            (200, rotated),
            list,
            (200, ["items": [], "nextSyncToken": "cursor-2"]),
        ])
        let session = ProviderCalendarSession(engine: engine, vault: vault, transport: fixture)
        _ = await connect(session)
        let source = try XCTUnwrap(session.accounts.first?.calendars.first)
        await session.select(source)
        let snapshot = try XCTUnwrap(engine.externalSnapshots.first)
        await session.refresh()
        XCTAssertEqual(session.problems[source.id], ProviderFailure.reconnect.errorDescription)
        XCTAssertEqual(engine.externalSnapshots, [snapshot])
        let relaunched = ProviderCalendarSession(engine: engine, vault: vault, transport: fixture)
        await relaunched.refresh()
        XCTAssertEqual(relaunched.accounts.first?.selected[source.id], "Library")
        XCTAssertEqual(engine.externalSnapshots.first?.events.count, 0)
        let stored = await vault.data.values.flatMap { $0 }
        XCTAssertEqual(stored.map(\.refreshToken), ["rotated"])
    }

    func testScopeChangeDiscardsLatePagesAndBlocksOldEdits() async throws {
        let engine = makeEngine()
        let fixture = try ProviderFixture(signIn + [
            visible,
            list,
            (200, ["items": [], "nextSyncToken": "cursor-2"]),
        ]) { ordinal in
            if ordinal == 6 {
                await MainActor.run { engine.syncMonitor.account = .connected("another-identity") }
            }
        }
        let session = ProviderCalendarSession(engine: engine, vault: MemoryProviderVault(), transport: fixture)
        _ = await connect(session)
        let source = try XCTUnwrap(session.accounts.first?.calendars.first)
        await session.select(source)
        let snapshot = try XCTUnwrap(engine.externalSnapshots.first)
        let edit = try session.newEvent(in: source, start: Date())
        await session.refresh()
        XCTAssertEqual(engine.externalSnapshots, [snapshot])
        XCTAssertTrue(session.accounts.isEmpty)
        do {
            try await session.commit(edit)
            XCTFail("An edit survived a scope change")
        } catch { XCTAssertEqual(error as? ProviderFailure, .unavailable) }
        engine.syncMonitor.account = .resolving
        let connected = await connect(session)
        XCTAssertFalse(connected)
        XCTAssertFalse(session.available)
    }

    func testSignOutDuringPreflightNeverSubmitsAWrite() async throws {
        let engine = makeEngine()
        let fixture = try ProviderFixture(signIn + [visible, (200, calendar)]) { ordinal in
            if ordinal == 5 {
                await MainActor.run { engine.syncMonitor.account = .signedOut }
            }
        }
        let session = ProviderCalendarSession(engine: engine, vault: MemoryProviderVault(), transport: fixture)
        _ = await connect(session)
        let source = try XCTUnwrap(session.accounts.first?.calendars.first)
        await session.select(source)
        var edit = try session.newEvent(in: source, start: Date())
        edit.draft.title = "Withheld"
        do {
            try await session.commit(edit)
            XCTFail("Late write")
        } catch { XCTAssertTrue(error is CancellationError) }
        let calls = await fixture.calls
        XCTAssertEqual(calls.last?.httpMethod, "GET")
    }

    func testRemoteRemovalBlocksAutoPullAndRequiresSuccessfulResubscription() async throws {
        let engine = makeEngine()
        let fixture = try ProviderFixture(signIn + [visible, list, (503, [:]), visible])
        let session = ProviderCalendarSession(engine: engine, vault: MemoryProviderVault(), transport: fixture)
        _ = await connect(session)
        let source = try XCTUnwrap(session.accounts.first?.calendars.first)
        await session.select(source)
        engine.syncMonitor.externalSnapshots = []
        engine.syncMonitor.removedExternalCalendars[source.id] = Date()
        await session.refresh()
        XCTAssertTrue(engine.externalSnapshots.isEmpty)
        XCTAssertNil(session.accounts.first?.selected[source.id])
        await session.select(source)
        XCTAssertTrue(engine.syncMonitor.resumingExternalCalendars.isEmpty)
        await session.select(source)
        XCTAssertTrue(engine.syncMonitor.resumingExternalCalendars.contains(source.id))
        XCTAssertEqual(engine.externalSnapshots.count, 1)
    }

    func testWrongAccountReconnectDoesNotOverwriteGrantOrCalendarSelection() async throws {
        let engine = makeEngine()
        let fixture = try ProviderFixture(signIn + [visible, (200, token), (200, ["sub": "someone-else"])])
        let session = ProviderCalendarSession(engine: engine, vault: MemoryProviderVault(), transport: fixture)
        _ = await connect(session)
        let source = try XCTUnwrap(session.accounts.first?.calendars.first)
        await session.select(source)
        let connected = await connect(session, replacing: session.accounts.first)
        XCTAssertFalse(connected)
        XCTAssertEqual(session.message, ProviderFailure.accountMismatch.errorDescription)
        XCTAssertEqual(session.accounts.first?.selected[source.id], "Library")
        XCTAssertEqual(session.accounts.count, 1)
    }

    func testConfirmedWriteAndFailedReadbackDoNotEncourageDuplicateSave() async throws {
        let engine = makeEngine()
        let fixture = try ProviderFixture(signIn + [visible, (200, calendar), (201, ["id": "new"]), (503, [:])])
        let session = ProviderCalendarSession(engine: engine, vault: MemoryProviderVault(), transport: fixture)
        _ = await connect(session)
        let source = try XCTUnwrap(session.accounts.first?.calendars.first)
        await session.select(source)
        var edit = try session.newEvent(in: source, start: Date())
        edit.draft.title = "Added"
        try await session.commit(edit)
        XCTAssertTrue(session.message?.contains("saved") == true)
        XCTAssertEqual(session.problems[source.id], ProviderFailure.busy.errorDescription)
        XCTAssertEqual(engine.externalSnapshots.first?.events.count, 1)
    }

    func testAccountStateExplanationsAndDemoModeBlockAllLiveAccess() async throws {
        let engine = makeEngine()
        let fixture = try ProviderFixture([])
        let session = ProviderCalendarSession(engine: engine, vault: MemoryProviderVault(), transport: fixture)
        XCTAssertNil(session.unavailableReason)
        for state in [CalendarAccount.signedOut, .unavailable, .resolving, .differentAccount] {
            engine.syncMonitor.account = state
            XCTAssertFalse(session.available)
            XCTAssertFalse(try XCTUnwrap(session.unavailableReason).isEmpty)
            await session.refresh()
        }
        engine.syncMonitor.account = .localOnly
        XCTAssertFalse(engine.providerCalendars.available, "Temporary data must never use the real vault")
        let calls = await fixture.calls
        XCTAssertTrue(calls.isEmpty)
    }
}

extension ProviderSessionTests {
    func testProviderPullPersistsAndReopensInAReadOnlyEngineWithoutTheGrant() async throws {
        let engine = CalendarEngine()
        engine.year = 2026
        engine.syncMonitor.account = .connected("identity")
        let fixture = try ProviderFixture(signIn + [visible])
        let session = ProviderCalendarSession(engine: engine, vault: MemoryProviderVault(), transport: fixture)
        _ = await connect(session)
        let source = try XCTUnwrap(session.accounts.first?.calendars.first)
        await session.select(source)
        let snapshot = try XCTUnwrap(engine.externalSnapshots.first)
        let id = try XCTUnwrap(snapshot.events.first?.boxID)
        XCTAssertTrue(engine.isProviderEvent(id))
        XCTAssertTrue(engine.imported.bands.contains { $0.id == id && $0.title == "Fixture" })
        try await session.signOut(XCTUnwrap(session.accounts.first))
        let reopened = CalendarEngine(cloudReadOnly: true)
        XCTAssertEqual(reopened.externalSnapshots, [snapshot])
        XCTAssertTrue(reopened.isProviderEvent(id))
        XCTAssertTrue(reopened.isImported(id))
        let locked = ProviderCalendarSession(engine: reopened, vault: MemoryProviderVault(), transport: fixture)
        XCTAssertNotNil(locked.unavailableReason)
        let allowed = await connect(locked)
        XCTAssertFalse(allowed)
        XCTAssertThrowsError(try locked.editEvent(boxID: id))
        try await session.remove(calendarID: snapshot.id, context: XCTUnwrap(session.contextID))
        let removed = CalendarEngine(cloudReadOnly: true)
        XCTAssertTrue(removed.externalSnapshots.isEmpty)
        XCTAssertNotNil(removed.externalCalendarRemoved(at: snapshot.id))
    }

    func testStaleConfirmationCannotChangeAnIdenticallyNamedAccountInAnotherScope() async throws {
        let engine = makeEngine()
        let fixture = try ProviderFixture(signIn + signIn + [visible])
        let session = ProviderCalendarSession(engine: engine, vault: MemoryProviderVault(), transport: fixture)
        _ = await connect(session)
        let originalContext = try XCTUnwrap(session.contextID)
        let account = try XCTUnwrap(session.accounts.first)
        let source = try XCTUnwrap(account.calendars.first)
        engine.syncMonitor.account = .connected("different-identity")
        _ = await connect(session)
        XCTAssertNotEqual(session.contextID, originalContext)
        await session.select(source, context: originalContext)
        XCTAssertNil(session.accounts.first?.selected[source.id])
        await session.select(source)
        XCTAssertEqual(engine.externalSnapshots.count, 1)
        await session.remove(calendarID: source.id, context: originalContext)
        XCTAssertEqual(engine.externalSnapshots.count, 1)
        await session.signOut(account)
        XCTAssertEqual(session.accounts.count, 1)
        XCTAssertEqual(session.accounts.first?.selected[source.id], source.title)
    }

    func testAnUnstoredBatchCannotAdvanceTheCursor() async throws {
        let engine = makeEngine()
        let fixture = try ProviderFixture(signIn + [visible, list, visible])
        let session = ProviderCalendarSession(engine: engine, vault: MemoryProviderVault(), transport: fixture)
        let accept = engine.onExternalCalendarSnapshot
        engine.onExternalCalendarSnapshot = { [weak engine] _ in engine?.syncMonitor.externalStoreError = true }
        _ = await connect(session)
        let source = try XCTUnwrap(session.accounts.first?.calendars.first)
        await session.select(source)
        XCTAssertEqual(session.message, ProviderFailure.storage.errorDescription)
        engine.onExternalCalendarSnapshot = accept
        await session.refresh()
        let calls = await fixture.calls
        let query = try XCTUnwrap(calls.last?.url?.query)
        XCTAssertTrue(query.contains("timeMin="))
        XCTAssertFalse(query.contains("syncToken="))
        XCTAssertEqual(engine.externalSnapshots.first?.events.count, 1)
    }

    func testYearChangesDuringPullCoalesceAndExpandCoverage() async throws {
        let engine = makeEngine()
        let fixture = try ProviderFixture(signIn + [visible, list, visible]) { ordinal in
            if ordinal == 4 {
                await MainActor.run {
                    engine.year = 2030
                    engine.providerCalendars.scheduleRefresh()
                    engine.year = 2031
                    engine.providerCalendars.scheduleRefresh()
                }
            }
        }
        let session = ProviderCalendarSession(engine: engine, vault: MemoryProviderVault(), transport: fixture)
        engine.providerCalendars = session
        let updated = expectation(description: "Refresh after year change")
        let to = try ProviderDates.day("2033-01-01")
        engine.onExternalCalendarSnapshot = { [weak engine] result in
            engine?.syncMonitor.externalSnapshots = [result]
            if result.to == to {
                updated.fulfill()
            }
        }
        _ = await connect(session)
        let source = try XCTUnwrap(session.accounts.first?.calendars.first)
        await session.select(source)
        await fulfillment(of: [updated], timeout: 3)
        let calls = await fixture.calls
        XCTAssertEqual(calls.count, 6)
        let scope = try XCTUnwrap(engine.externalSnapshots.first)
        XCTAssertEqual(scope.from, try ProviderDates.day("2025-01-01"))
        XCTAssertEqual(scope.to, to)
    }

    func testActualCalendarSwitchRejectsALateProviderPage() async throws {
        let engine = makeEngine()
        let fixture = try ProviderFixture(signIn + [visible]) { ordinal in
            if ordinal == 4 {
                await MainActor.run { _ = engine.createCalendar(named: "Other") }
            }
        }
        let session = ProviderCalendarSession(engine: engine, vault: MemoryProviderVault(), transport: fixture)
        _ = await connect(session)
        let source = try XCTUnwrap(session.accounts.first?.calendars.first)
        let before = engine.activeCalendarId
        defer { engine.switchCalendar(to: before) }
        await session.select(source)
        XCTAssertNotEqual(engine.activeCalendarId, before)
        XCTAssertTrue(engine.externalSnapshots.isEmpty)
        XCTAssertTrue(session.accounts.isEmpty)
    }
}
