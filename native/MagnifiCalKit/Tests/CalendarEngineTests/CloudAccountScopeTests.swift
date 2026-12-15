@testable import CalendarEngine
import XCTest

final class CloudAccountScopeTests: XCTestCase {
    func testAccountChangesNeverFallBackToStoredCredentials() throws {
        let key = try XCTUnwrap(CalendarAccount.resolve(userRecordName: "user-1", owner: nil).scope)
        XCTAssertFalse(key.contains("user-1"))
        XCTAssertNotEqual(key, CalendarAccount.localOnly.scope)
        XCTAssertEqual(CalendarAccount.resolve(userRecordName: "user-1", owner: key), .connected(key))
        XCTAssertEqual(CalendarAccount.resolve(userRecordName: "user-2", owner: key), .differentAccount)
        XCTAssertNotEqual(CalendarAccount.resolve(userRecordName: "user-2", owner: nil).scope, key)
        for state in [CalendarAccount.differentAccount, .signedOut, .resolving, .unavailable] {
            XCTAssertNil(state.scope)
        }
    }
}
