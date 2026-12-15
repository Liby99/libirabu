// Synthetic data only. The shell wrapper links just the two Release modules and
// sets a disposable home and calendar store. No window, UI or provider session.
@testable import CalendarEngine
import CalendarGeometry
import CryptoKit
import Foundation

@MainActor @main
enum ExternalDisplayBench {
    typealias Snapshot = ExternalCalendarSnapshot
    typealias Event = Snapshot.Event
    static let zone = "America/New_York"

    enum Workload: String {
        case dense, overnight, repeatedHour, allDay, mixed, nativeOnly
    }

    struct Output: Encodable {
        let timed: [TimedEvent]
        let bands: [BandEvent]

        func digest() throws -> String {
            let encoder = JSONEncoder()
            encoder.outputFormatting = [.sortedKeys]
            return try SHA256.hash(data: encoder.encode(self)).map { String(format: "%02x", $0) }.joined()
        }
    }

    static func main() throws {
        guard CalendarEngine.demoScene == "bench-external-display",
              ProcessInfo.processInfo.environment["CC_DEMO_DATADIR"]?.isEmpty == false,
              let repeats = CommandLine.arguments.dropFirst().first.flatMap(Int.init), repeats >= 3 else {
            print("Run scripts/bench-external-display.sh with RUNS of at least 3")
            exit(2)
        }
        print("stage,scenario,external,native,timed,bands,repeats,first_ms,median_ms,worst_ms,sha256")
        let engine = CalendarEngine(cloudReadOnly: true)
        engine.mainTz = zone
        let cases: [(Workload, Int)] = [
            (.dense, 1000), (.dense, 5000), (.dense, 10000), (.overnight, 10000),
            (.repeatedHour, 10000), (.allDay, 10000), (.mixed, 1000), (.mixed, 5000),
            (.mixed, 10000), (.nativeOnly, 10000),
        ]
        for (kind, n) in cases {
            let rows = fixture(kind, count: n)
            let localCount = kind == .nativeOnly ? n : (kind == .mixed ? n / 5 : 0)
            let local = (0 ..< localCount).map {
                TimedEvent(id: localID($0), year: 2026, month: 6, day: 1 + $0 % 28,
                           startHour: 9, endHour: 10, title: "Local", color: "green")
            }
            engine.imported.events = local
            engine.imported.bands = []
            engine.syncMonitor.externalSnapshots = rows.isEmpty ? [] : [Snapshot(
                provider: .google, accountID: "sample", calendarID: "sample", title: "Synthetic",
                receivedAt: DeadlineTZ.instant(2026, 0, 1, 0), from: DeadlineTZ.instant(2026, 0, 1, 0),
                to: DeadlineTZ.instant(2031, 0, 1, 0), events: rows
            )]
            if !rows.isEmpty {
                try report("project", kind, count: rows.count, native: 0, repeats: repeats) {
                    var result = ExternalDisplayRows()
                    for event in rows {
                        result.append(event, zone: zone)
                    }
                    return Output(timed: result.timed, bands: result.bands)
                }
            }
            try report("refresh", kind, count: rows.count, native: localCount, repeats: repeats) {
                engine.refreshExternalDisplay()
                return Output(timed: engine.imported.events, bands: engine.imported.bands)
            }
        }
    }

    private static func localID(_ index: Int) -> String {
        "apple-synthetic-\(index)-20260715-0900"
    }

    /// Feed the actual provider row shape including 64-byte occurrence keys.
    /// The exceptional cases deliberately concentrate clock and year boundaries.
    static func fixture(_ scenario: Workload, count: Int) -> [Event] {
        guard scenario != .nativeOnly else { return [] }
        let year = DeadlineTZ.instant(2026, 0, 1, 0)
        let july = DeadlineTZ.instant(2026, 6, 1, 0)
        let repeated = DeadlineTZ.instant(2026, 10, 1, 5.75)
        return (0 ..< count).map { i in
            let shape: Workload = switch scenario {
            case .mixed:
                switch i % 100 {
                case 0: .repeatedHour
                case 1 ... 8: .overnight
                case 9 ... 19: .allDay
                default: .dense
                }
            default: scenario
            }
            let key = scenario == .mixed && i % 10 == 8
                ? Snapshot.opaqueID("import", localID(i / 10)) : Snapshot.opaqueID("sample", String(i))
            let day = (i * 109) % (scenario == .mixed ? 1826 : 365)
            let start: Date, seconds: Double
            switch shape {
            case .dense:
                start = year.addingTimeInterval(Double(day * 86400 + 13 * 3600 + (i % 24) * 900 + i % 60))
                seconds = Double(1800 + (i % 5) * 900)
            case .overnight:
                start = july.addingTimeInterval(Double((i % 28) * 86400 + 3 * 3600 + 1800))
                seconds = i % 4 == 0 ? 1800 : 7200 // NYC: ends exactly at midnight or next day
            case .repeatedHour:
                start = repeated // 01:45 EDT to 01:15 EST on the fall-back Sunday
                seconds = 1800
            case .allDay:
                start = year.addingTimeInterval(Double(day * 86400))
                seconds = Double((1 + i % 7) * 86400)
            default: preconditionFailure()
            }
            return Event(id: key, title: "Meeting \(i)", start: start, end: start.addingTimeInterval(seconds),
                         allDay: shape == .allDay, color: i % 2 == 0 ? "blue" : "purple")
        }
    }

    static func report(_ stage: String, _ scenario: Workload, count: Int, native: Int,
                       repeats: Int, perform: () -> Output) throws {
        let samples = (0 ... repeats).map { _ -> Double in
            let begin = DispatchTime.now().uptimeNanoseconds
            let output = perform()
            return withExtendedLifetime(output) {
                Double(DispatchTime.now().uptimeNanoseconds - begin) / 1_000_000
            }
        }
        let sorted = samples.dropFirst().sorted()
        // Generate the ordered row digest outside the measured work.
        let output = perform()
        let times = [samples[0], sorted[sorted.count / 2], sorted.last!]
        let counts = [count, native, output.timed.count, output.bands.count, repeats].map(String.init)
        let values = times.map { String(format: "%.3f", $0) }
        let digest = try output.digest()
        print(([stage, scenario.rawValue] + counts + values + [digest]).joined(separator: ","))
    }
}
