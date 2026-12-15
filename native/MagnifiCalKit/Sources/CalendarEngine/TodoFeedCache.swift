import CalendarGeometry
import Foundation

/// A value snapshot of just the feed inputs. No engine or store crosses to
/// the background worker. The next refresh only retains its own snapshot.
struct TodoFeedInput: Sendable {
    enum Dates: Equatable, Sendable {
        case timed(Int, Int, Int, CGFloat, CGFloat, String?)
        case band(Int, Int, Int, Int)
        case deadline(Int, Int, Int, CGFloat, String?)
    }

    let calendar: String
    let zone: String
    let today: String
    let gen: Int
    let noteGen: Int
    let notes: [String: String]
    var dates: [Dates] = []
    var sources: [TodoSource] = []
    var deadlines: [Deadline] = []
}

/// Immutable publication shared by the dashboard and the next refresh. The
/// source positions and ranges reference rows in todos, avoiding another
/// retained copy of every ParsedTodo.
final class TodoFeedCache: Sendable {
    let input: TodoFeedInput
    let todos: [ParsedTodo]
    let projects: [Project]
    private let eventSources: [Int]
    private let noteRanges: [String: Range<Int>]

    var gen: Int {
        input.gen
    }

    var noteGen: Int {
        input.noteGen
    }

    var today: String {
        input.today
    }

    init(input: TodoFeedInput, previous: TodoFeedCache?) {
        self.input = input
        let prior = previous?.input.calendar == input.calendar && previous?.today == input.today ? previous : nil
        var retained = [Bool](repeating: false, count: input.sources.count)
        var additions: [(index: Int, task: ParsedTodo)] = []
        for (i, source) in input.sources.enumerated() {
            if let prior, prior.input.sources.indices.contains(i),
               source.matches(prior.input.sources[i]) {
                retained[i] = true
            } else {
                for task in TodoIndex.parseTodos(source, today: input.today) {
                    additions.append((i, task))
                }
            }
        }

        // indexTodos uses a stable sort of the source-ordered task lines.
        // Keep that order across equal comparisons by merging on source index.
        additions.sort { TodoIndex.orderedBefore($0.task, $1.task) }
        var rows = [ParsedTodo]()
        var origins = [Int]()
        rows.reserveCapacity(prior?.todos.count ?? additions.count)
        origins.reserveCapacity(prior?.eventSources.count ?? additions.count)
        var next = 0
        if let prior {
            for (row, source) in prior.eventSources.enumerated() where source < retained.count && retained[source] {
                let old = prior.todos[row]
                while next < additions.count {
                    let new = additions[next]
                    if TodoIndex.orderedBefore(old, new.task) ||
                        (source < new.index && !TodoIndex.orderedBefore(new.task, old)) {
                        break
                    }
                    rows.append(new.task)
                    origins.append(new.index)
                    next += 1
                }
                rows.append(old)
                origins.append(source)
            }
        }
        for new in additions.dropFirst(next) {
            rows.append(new.task)
            origins.append(new.index)
        }
        eventSources = origins

        // Daily and scope notes follow the event sort, in storage-key and line
        // order. Reparse the entire changed note so indentation stays correct.
        var ranges = [String: Range<Int>](minimumCapacity: input.notes.count)
        for (key, text) in input.notes.sorted(by: { $0.key < $1.key }) {
            let start = rows.count
            if let prior, let i = prior.input.notes.index(forKey: key),
               key.utf8.elementsEqual(prior.input.notes[i].key.utf8),
               text.utf8.elementsEqual(prior.input.notes[i].value.utf8), let range = prior.noteRanges[key] {
                rows.append(contentsOf: prior.todos[range])
            } else {
                rows.append(contentsOf: CalendarEngine.parseFeedNote(key: key, text: text, today: input.today))
            }
            ranges[key] = start ..< rows.count
        }
        noteRanges = ranges
        todos = rows
        projects = ProjIndex.build(todos: rows, sources: input.sources, deadlines: input.deadlines, today: input.today)
    }
}

private extension TodoSource {
    /// Swift String equality accepts canonically equivalent text. The editor
    /// needs the actual raw UTF-8 of each line, including titles and tag casing.
    func matches(_ old: TodoSource) -> Bool {
        func same(_ a: String, _ b: String) -> Bool {
            a.utf8.elementsEqual(b.utf8)
        }
        func optional(_ a: String?, _ b: String?) -> Bool {
            if let a, let b {
                return same(a, b)
            }
            return a == nil && b == nil
        }
        guard kind == old.kind, same(id, old.id), same(title, old.title), same(color, old.color),
              start == old.start, end == old.end, optional(originTz, old.originTz),
              tags.elementsEqual(old.tags, by: same), optional(notes, old.notes),
              occurrenceNotes?.count == old.occurrenceNotes?.count else { return false }
        if let occurrences = occurrenceNotes, let previous = old.occurrenceNotes {
            for (key, value) in occurrences {
                guard let i = previous.index(forKey: key), same(key, previous[i].key),
                      same(value, previous[i].value) else { return false }
            }
        }
        return true
    }
}
