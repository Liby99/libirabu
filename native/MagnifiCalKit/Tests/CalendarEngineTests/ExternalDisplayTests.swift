@testable import CalendarEngine
import CalendarGeometry
import XCTest

@MainActor
final class ExternalDisplayTests: XCTestCase {
    private typealias Snapshot = ExternalCalendarSnapshot
    private typealias Event = Snapshot.Event

    func testNewYorkBoundariesAreHalfOpenAndUseActualClockOffsets() {
        let zone = "America/New_York"
        let spring = DeadlineTZ.instant(2026, 2, 8, 0)
        let fall = DeadlineTZ.instant(2026, 10, 1, 0)
        var rows = ExternalDisplayRows()
        func add(_ id: String, _ day: Date, _ a: Double, _ b: Double) {
            rows.append(Event(id: id, title: id, start: day.addingTimeInterval(a * 3600),
                              end: day.addingTimeInterval(b * 3600)), zone: zone)
        }
        add("spring", spring, 6.5, 7.5) // 01:30 EST to 03:30 EDT
        add("exact", spring, 27, 28) // midnight at +28h UTC on the short day
        add("long", fall, 4, 30) // midnight at +29h UTC on the long day
        add("repeated", fall, 5.75, 6.25)
        add("first", fall, 5.25, 5.5)
        add("second", fall, 6.25, 6.5)
        add("zero", fall, 2, 2)
        add("backwards", fall, 2, 1)
        XCTAssertEqual(rows.timed.map(\.id), [
            "external-spring", "external-exact", "external-long", "external-long-2026-11-2",
            "external-repeated", "external-first", "external-second",
        ])
        XCTAssertEqual(rows.timed.map(\.day), [8, 8, 1, 2, 1, 1, 1])
        XCTAssertEqual(rows.timed.map(\.startHour), [1.5, 23, 0, 0, 1.75, 1.25, 1.25])
        XCTAssertEqual(rows.timed.map(\.endHour), [3.5, 24, 24, 1, 2.25, 1.5, 1.5])
        XCTAssertTrue(rows.timed.allSatisfy { $0.anchorTz == zone })
    }

    func testFloatingDatesNeverReuseTimedBoundariesAndSplitAtYearOnly() {
        let start = DeadlineTZ.instant(2024, 11, 30, 0)
        let end = DeadlineTZ.instant(2026, 0, 3, 0)
        var rows = ExternalDisplayRows()
        for (index, zone) in ["Pacific/Kiritimati", "AOE", "auto", "Asia/Kathmandu"].enumerated() {
            let key = String(index)
            rows.append(Event(id: key, title: "Overnight", start: start, end: start.addingTimeInterval(3600)),
                        zone: zone)
            rows.append(Event(id: key + "b", title: "Floating", start: start, end: end, allDay: true), zone: zone)
            XCTAssertEqual(rows.bands.suffix(3).map(\.id), [
                "external-" + key + "b", "external-" + key + "b-2025-1-1", "external-" + key + "b-2026-1-1",
            ])
            XCTAssertEqual(rows.bands.suffix(3).map(\.year), [2024, 2025, 2026])
            XCTAssertEqual(rows.bands.suffix(3).map(\.startDay), [30, 1, 1])
            XCTAssertEqual(rows.bands.suffix(3).map(\.endDay), [31, 365, 2])
            XCTAssertEqual(rows.timed.last?.anchorTz, DeadlineTZ.concrete(zone))
        }
        XCTAssertEqual(rows.timed.first?.startHour, 14)
        XCTAssertEqual(rows.timed[1].startHour, 12)
        XCTAssertEqual(rows.timed[1].day, 29)
        XCTAssertEqual(rows.timed.last?.startHour, 5.75)
        let leap = DeadlineTZ.instant(2024, 1, 28, 0)
        rows.append(Event(id: "leap", title: "Leap", start: leap, end: DeadlineTZ.instant(2024, 2, 2, 0),
                          allDay: true), zone: "Pacific/Apia")
        XCTAssertEqual(rows.bands.last?.endDay, 30)
        rows.append(Event(id: "legacy", title: "Partial", start: leap.addingTimeInterval(60),
                          end: DeadlineTZ.instant(2024, 2, 2, 0), allDay: true), zone: "UTC")
        XCTAssertEqual(rows.bands.last?.endDay, 29)
    }

    func testRefreshPreservesSourceOrderNativePrecedenceAndSynchronousInvalidation() {
        let previous = ProcessInfo.processInfo.environment["CC_DEMO_DATADIR"]
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        setenv("CC_DEMO_DATADIR", dir.path, 1)
        defer {
            if let previous {
                setenv("CC_DEMO_DATADIR", previous, 1)
            } else {
                unsetenv("CC_DEMO_DATADIR")
            }
            try? FileManager.default.removeItem(at: dir)
        }
        let engine = CalendarEngine(cloudReadOnly: true)
        engine.mainTz = "UTC"
        let local = TimedEvent(id: "apple-sample", year: 2026, month: 0, day: 1, startHour: 9,
                               endHour: 10, title: "Native", color: "green")
        let band = BandEvent(id: "gcal-test", year: 2026, month: 0, track: 1, startDay: 3,
                             endDay: 4, title: "Feed", color: "red")
        engine.imported.events = [local]
        engine.imported.bands = [band]
        let start = DeadlineTZ.instant(2026, 0, 1, 14)
        let end = start.addingTimeInterval(3600)
        func source(_ name: String, _ keys: [String]) -> Snapshot {
            let rows = keys.map { Event(id: $0, title: name, start: start, end: end) }
            return Snapshot(provider: .google, accountID: "sample", calendarID: name, title: name,
                            receivedAt: start, from: start, to: end, events: rows)
        }
        let first = source("First", [Snapshot.opaqueID("import", local.id), "A", "B"])
        let second = source("Second", ["B", "C", Snapshot.opaqueID("import", band.id)])
        engine.syncMonitor.externalSnapshots = [first, second]
        var changes = 0
        engine.onExternalDataChange = { changes += 1 }
        let previousGeneration = engine.displayGen
        let previousRevision = engine.chrome.contentRevision
        engine.refreshExternalDisplay()
        XCTAssertEqual(engine.displayGen, previousGeneration + 1)
        XCTAssertEqual(engine.chrome.contentRevision, previousRevision + 1)
        XCTAssertEqual(engine.imported.events.map(\.id), [local.id, "external-A", "external-B", "external-C"])
        XCTAssertEqual(engine.imported.events.map(\.title), [local.title, "First", "First", "Second"])
        XCTAssertEqual(engine.imported.bands, [band])
        engine.select("external-B")
        engine.mainTz = "America/New_York"
        XCTAssertEqual(changes, 2)
        XCTAssertEqual(engine.selectedId, "external-B")
        XCTAssertEqual(engine.imported.events.map(\.startHour), [9, 9, 9, 9])
        engine.syncMonitor.externalSnapshots = [second]
        engine.refreshExternalDisplay()
        XCTAssertEqual(engine.imported.events.map(\.id), [local.id, "external-B", "external-C"])
        XCTAssertEqual(engine.imported.events.last?.title, "Second")
        XCTAssertEqual(engine.imported.events[1].title, "Second")
        engine.syncMonitor.externalSnapshots = [source("Empty", [])]
        engine.refreshExternalDisplay()
        XCTAssertEqual(engine.imported.events, [local])
        XCTAssertEqual(engine.imported.bands, [band])
        XCTAssertNil(engine.selectedId)
        XCTAssertEqual(changes, 4)
    }
}
