import XCTest
@testable import OrbitCore
final class PersonalityTests: XCTestCase {
    let engine = OrbitEngine()
    func testGreeting() { let s = engine.respond(to: .greeted, state: OrbitState()); XCTAssertEqual(s.mood, .cheerful); XCTAssertEqual(s.energy, 75); XCTAssertEqual(s.interactions, 1) }
    func testFocus() { XCTAssertEqual(engine.respond(to: .focused, state: OrbitState()).mood, .focused) }
    func testEnergyBounds() { var s = OrbitState(); s.energy = 99; XCTAssertEqual(engine.respond(to: .completed, state: s).energy, 100); s.energy = 2; XCTAssertEqual(engine.respond(to: .evening, state: s).energy, 0) }
    func testQuietPreferenceSurvives() { var s = OrbitState(); s.quietMode = true; XCTAssertTrue(engine.respond(to: .greeted, state: s).quietMode) }
    func testRoundTrip() throws { let s = engine.respond(to: .completed, state: OrbitState()); XCTAssertEqual(try JSONDecoder().decode(OrbitState.self, from: JSONEncoder().encode(s)), s) }
    func testAllEvents() { for event in OrbitEvent.allCases { let s = engine.respond(to: event, state: OrbitState()); XCTAssertFalse(s.lastMessage.isEmpty); XCTAssertEqual(s.interactions, 1) } }
}
