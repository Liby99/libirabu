@testable import CalendarEngine
import CalendarGeometry
import XCTest

@MainActor
final class TodoFeedCacheTests: XCTestCase {
    private let today = "2026-07-15"

    override func setUp() {
        super.setUp()
        redirectStoreToTemp()
    }

    override func tearDown() {
        try? FileManager.default.removeItem(at: calendarKitBaseDir())
        unsetenv("CC_DEMO_DATADIR")
        super.tearDown()
    }

    private func event(_ id: String) -> TimedEvent {
        TimedEvent(id: id, year: 2026, month: 6, day: 15, startHour: 0.5, endHour: 1.5,
                   title: "Meeting", color: "blue", anchorTz: "Asia/Tokyo")
    }

    /// Compare with a completely fresh projection, including byte spelling
    /// (Swift String equality alone accepts different normalization forms).
    private func check(_ engine: CalendarEngine, day: String? = nil) throws {
        let date = day ?? today
        let sources = engine.todoSources()
        let expected = CalendarEngine.buildFeedPure(sources: sources, dailyNotes: engine.items.dailyNotes, today: date)
        let actual = engine.todoFeed(today: date)
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        XCTAssertEqual(try encoder.encode(actual), try encoder.encode(expected))
        let charts = ProjIndex.build(todos: expected, sources: sources, deadlines: engine.items.deadlines.map {
            engine.displayDeadline($0)
        }, today: date)
        let cached = engine.projFeed(today: date)
        XCTAssertEqual(cached.map(\.key), charts.map(\.key))
        for (a, b) in zip(cached, charts) {
            XCTAssertEqual(a.lastActivity, b.lastActivity)
            XCTAssertEqual(try encoder.encode(a.tasks.map(\.todo)), try encoder.encode(b.tasks.map(\.todo)))
            XCTAssertEqual(a.tasks.map { [$0.start, $0.end, $0.due, $0.color] },
                           b.tasks.map { [$0.start, $0.end, $0.due, $0.color] })
            XCTAssertEqual(a.events.map { [$0.id, $0.title, $0.color, $0.start, $0.end] },
                           b.events.map { [$0.id, $0.title, $0.color, $0.start, $0.end] })
            XCTAssertEqual(try encoder.encode(a.deadlines), try encoder.encode(b.deadlines))
        }
        XCTAssertEqual(engine.todoFeedCache?.gen, engine.caches.editGen)
        XCTAssertEqual(engine.todoFeedCache?.noteGen, engine.caches.noteGen)
    }

    func testChangedSourcesMergeStablyAndReparseTheWholeNote() throws {
        let engine = CalendarEngine(cloudReadOnly: true)
        engine.mainTz = "America/New_York"
        let task = "- [ ] Same @project:test p:!!"
        let key = "b@2026-7-22"
        engine.items.events = ["a", "b", "c"].map(event)
        for item in engine.items.events {
            engine.items.richById[item.id] = RichFields(notes: task)
        }
        engine.items.richById["b"]?.occurrenceNotes = [key: task, "b@2026-6-15": task]
        engine.items.dailyNotes = [
            today: "- [ ] Today start:tomorrow\n    - [ ] Child",
            "week:2026-07-12": "- [ ] Weekly @project:test",
            "month:2026-07": "- [ ] Monthly\n- [ ] Day due:today",
        ]
        try check(engine)
        for id in ["b", "a", "c", "a", "b"] {
            let text = try XCTUnwrap(TodoIndex.toggleTodoLine(engine.notes(id), line: 1, stamp: today))
            engine.applyTodoNote(eventId: id, occKey: nil, value: text)
            engine.todoFeedRefreshNow(today: today)
            try check(engine)
        }
        engine.setOccNote("b", key, "- [ ] Parent\n    - [ ] Nested #tag @alex\n    - [ ] Other")
        engine.setDailyNote("month:2026-07", "- [ ] Monthly @project:new")
        engine.setDailyNote("week:2026-07-12", "")
        engine.setDailyNote(today, "- [ ] Parent\nProse\n    - [ ] Child\n- [ ] Next")
        engine.todoFeedRefreshNow(today: today)
        try check(engine)
        engine.setOccNote("b", key, "")
        engine.items.events.reverse()
        engine.items.events.insert(event("d"), at: 1)
        engine.items.richById["d"] = RichFields(notes: task)
        engine.todoFeedRefreshNow(today: today)
        try check(engine)
        engine.items.events.removeLast(2)
        engine.todoFeedRefreshNow(today: today)
        try check(engine)
        try check(engine, day: "2026-07-16")
    }

    func testRawUTF8AndMetadataChangesCannotReuseEquivalentText() throws {
        let engine = CalendarEngine(cloudReadOnly: true)
        engine.items.events = [event("id")]
        for word in ["é", "e\u{301}"] {
            engine.items.events[0].title = word
            engine.items.richById["id"] = RichFields(notes: "- [ ] Main \(word)", tags: [word],
                                                     occurrenceNotes: ["occ": "- [ ] Visit \(word)"])
            engine.items.dailyNotes[today] = "- [ ] \(word)"
            engine.caches.noteGen &+= 1
            engine.todoFeedRefreshNow(today: today)
            try check(engine)
            let rows = engine.todoFeed(today: today)
            XCTAssertEqual(rows.count, 3)
            XCTAssertTrue(rows.allSatisfy { $0.raw.utf8.suffix(word.utf8.count).elementsEqual(word.utf8) })
        }
    }

    func testZoneDateBandSpillAndProjectMetadataInvalidateSynchronously() throws {
        let engine = CalendarEngine(cloudReadOnly: true)
        engine.mainTz = "UTC"
        engine.items.events = [event("meeting")]
        engine.items.bands = [BandEvent(id: "trip", year: 2026, month: 11, track: 1, startDay: 31, endDay: 33,
                                        title: "Trip", color: "red")]
        engine.items.deadlines = [Deadline(id: "end", year: 2026, month: 6, day: 15, hour: 2,
                                           title: "End", color: "green", anchorTz: "Asia/Tokyo")]
        for key in ["meeting", "trip", "end"] {
            engine.items.richById[key] = RichFields(notes: "@project:group\n- [ ] Task @project:group followup:3d")
        }
        try check(engine)
        engine.mainTz = "Asia/Tokyo"
        engine.todoFeedRefreshNow(today: today)
        try check(engine)
        engine.items.events[0].title = "Revised"
        engine.items.events[0].color = "purple"
        engine.items.events[0].day += 1
        engine.items.events[0].anchorTz = "Pacific/Kiritimati"
        engine.items.bands[0].endDay += 3
        engine.items.deadlines[0].day -= 1
        engine.items.deadlines[0].title = "Revised milestone"
        engine.items.richById["meeting"]?.tags = ["proj-hide"]
        engine.items.richById["trip"]?.occurrenceNotes = ["trip@2027-0-2": "@project:visit"]
        engine.caches.editGen &+= 1
        engine.todoFeedRefreshNow(today: today)
        try check(engine)
    }

    private func eventually(_ predicate: () -> Bool) async throws {
        for _ in 0 ..< 500 {
            if predicate() {
                return
            }
            try await Task.sleep(for: .milliseconds(10))
        }
        XCTFail("Feed did not settle")
    }

    func testRemoteInsertEditAndDeleteRefreshBothFeedsAfterStaleRead() async throws {
        let engine = CalendarEngine(cloudReadOnly: true)
        try check(engine)
        engine.applyRemote(events: [event("id")], rich: ["id": RichFields(notes: "- [ ] Original @project:first")],
                           dailyNotes: [today: "- [ ] Note"])
        XCTAssertTrue(engine.todoFeed(today: today).isEmpty)
        try await eventually { engine.todoFeedCache?.gen == engine.caches.editGen }
        try check(engine)
        engine.applyRemote(rich: ["id": RichFields(notes: "- [x] Revised @project:second", tags: ["Revised"])],
                           dailyNotes: [today: "- [ ] Second"])
        engine.rebuildFeedsInBackground(today: today)
        engine.applyRemote(dailyNotes: [today: "- [ ] Third"])
        try await eventually { engine.todoFeedCache?.gen == engine.caches.editGen }
        try check(engine)
        XCTAssertEqual(engine.projFeed(today: today).map(\.key), ["second"])
        engine.applyRemote(deletedIDs: ["id", CloudSync.dnoteRecordName(forKey: today)])
        engine.todoFeedRefreshNow(today: today)
        try check(engine)
        XCTAssertTrue(engine.todoFeed(today: today).isEmpty)
        XCTAssertTrue(engine.projFeed(today: today).isEmpty)
    }

    func testOlderBackgroundResultCannotReplaceLocalToggleOrTomorrow() async throws {
        let engine = CalendarEngine(cloudReadOnly: true)
        engine.setDailyNote(today, "- [ ] Now @project:local")
        try check(engine)
        let finished = { [weak cache = engine.todoFeedCache] in cache == nil }
        engine.rebuildFeedsInBackground(today: today)
        engine.setDailyNote(today, "- [x] Now @project:local")
        engine.todoFeedRefreshNow(today: today)
        let newest = engine.todoFeedCache
        try await eventually(finished)
        XCTAssertTrue(engine.todoFeedCache === newest)
        try check(engine)
        XCTAssertEqual(engine.projFeed(today: today).first?.tasks.first?.todo.done, true)
        engine.rebuildFeedsInBackground(today: today)
        let tomorrow = "2026-07-16"
        try check(engine, day: tomorrow)
        let newDay = engine.todoFeedCache
        // A second build for the new day is queued behind the old one.
        engine.rebuildFeedsInBackground(today: tomorrow)
        try await eventually { engine.todoFeedCache !== newDay }
        XCTAssertEqual(engine.todoFeedCache?.today, tomorrow)
        try check(engine, day: tomorrow)
    }

    func testSwitchAndRelaunchDoNotRetainAnotherCalendarOrPendingBuild() async throws {
        let engine = CalendarEngine()
        let home = engine.activeCalendarId
        engine.setDailyNote(today, "- [ ] Main @project:home")
        try check(engine)
        let finished = { [weak cache = engine.todoFeedCache] in cache == nil }
        engine.rebuildFeedsInBackground(today: today)
        let other = try XCTUnwrap(engine.createCalendar(named: "Other"))
        XCTAssertNil(engine.todoFeedCache)
        engine.setDailyNote(today, "- [ ] Other @project:away")
        try check(engine)
        engine.persistNow()
        let reopened = CalendarEngine()
        XCTAssertEqual(reopened.activeCalendarId, other)
        try check(reopened)
        XCTAssertEqual(reopened.projFeed(today: today).map(\.key), ["away"])
        engine.switchCalendar(to: home)
        try check(engine)
        let fresh = engine.todoFeedCache
        try await eventually(finished)
        XCTAssertTrue(engine.todoFeedCache === fresh)
        XCTAssertEqual(engine.projFeed(today: today).map(\.key), ["home"])
        XCTAssertEqual(reopened.projFeed(today: today).map(\.key), ["away"])
    }
}
