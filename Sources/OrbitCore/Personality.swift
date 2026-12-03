import Foundation

public enum OrbitMood: String, Codable, CaseIterable, Sendable {
    case curious, cheerful, calm, focused, sleepy
}
public enum OrbitEvent: String, Codable, CaseIterable, Sendable {
    case opened, greeted, focused, completed, evening, idle
}
public struct OrbitState: Codable, Equatable, Sendable {
    public var name: String = "Orbit"
    public var mood: OrbitMood = .curious
    public var energy: Int = 70
    public var interactions: Int = 0
    public var quietMode: Bool = false
    public var lastMessage: String = "Hey. I’m here whenever you need me."
    public init() {}
}
public struct OrbitEngine: Sendable {
    public init() {}
    public func respond(to event: OrbitEvent, state: OrbitState) -> OrbitState {
        var next = state
        next.interactions = min(max(0, next.interactions), Int.max - 1) + 1
        next.energy = min(100, max(0, next.energy))
        switch event {
        case .opened:
            next.mood = .curious
            next.lastMessage = "What are we getting into today?"
        case .greeted:
            next.mood = .cheerful; next.energy = min(100, next.energy + 5)
            next.lastMessage = "Oh, hi! I was hoping you’d stop by."
        case .focused:
            next.mood = .focused
            next.lastMessage = "I’ll keep things quiet while you concentrate."
        case .completed:
            next.mood = .cheerful; next.energy = min(100, next.energy + 10)
            next.lastMessage = "Tiny victory unlocked. Nice work."
        case .evening:
            next.mood = .sleepy; next.energy = max(0, next.energy - 10)
            next.lastMessage = "We can wind down whenever you’re ready."
        case .idle:
            next.mood = .calm
            next.lastMessage = "I’m right here. No rush."
        }
        return next
    }
}
