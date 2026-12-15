import Foundation

/// A deleted schedule still has a revision. Persist that tombstone across
/// termination so a late context cannot restore a signed-out calendar.
public struct WatchCalendarCache: Sendable {
    private struct Record: Codable, Sendable {
        var senderID: String?
        var revision: UInt64 = 0
        var retired: [String] = []
        var payload: Data?
    }

    private var record = Record()
    public private(set) var index: WatchCalendarIndex?

    public init() {}

    public init(restoring data: Data, now: Date) throws {
        record = try PropertyListDecoder().decode(Record.self, from: data)
        if let bytes = record.payload {
            let snapshot = try WatchCalendarWire.decode(bytes)
            guard record.senderID == snapshot.senderID, record.revision == snapshot.revision else {
                throw WatchCalendarWire.Failure.invalidHeader
            }
            index = WatchCalendarIndex(snapshot)
        }
        expire(at: now)
    }

    public func encoded() throws -> Data { try PropertyListEncoder().encode(record) }

    /// Only call with the active paired session's latest application context.
    /// Serialized processing keeps sender changes and snapshot swaps atomic.
    @discardableResult
    public mutating func receive(_ context: [String: Any], now: Date) throws -> Bool {
        let update = try WatchCalendarWire.read(context)
        guard !record.retired.contains(update.senderID) else { return false }
        if record.senderID == update.senderID {
            guard update.revision > record.revision else { return false }
        } else if let old = record.senderID {
            record.retired.append(old)
            record.retired = Array(record.retired.suffix(8))
        }
        record.senderID = update.senderID
        record.revision = update.revision
        switch update {
        case .reset:
            record.payload = nil
            index = nil
        case .snapshot(let snapshot):
            record.payload = context[WatchCalendarWire.payloadKey] as? Data
            index = WatchCalendarIndex(snapshot)
            expire(at: now)
        }
        return true
    }

    @discardableResult
    public mutating func expire(at now: Date) -> Bool {
        guard index?.isExpired(at: now) == true else { return false }
        record.payload = nil
        index = nil
        return true
    }
}
