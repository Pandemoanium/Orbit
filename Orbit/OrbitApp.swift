import SwiftUI
import Foundation

@main struct OrbitApp: App {
    @StateObject private var model = OrbitModel()
    var body: some Scene {
        WindowGroup { OrbitHome(model: model) }
    }
}

@MainActor final class OrbitModel: ObservableObject {
    @Published private(set) var state: OrbitState
    @Published private(set) var history: [String]
    private let engine = OrbitEngine()
    private let defaults = UserDefaults.standard
    init() {
        state = (UserDefaults.standard.data(forKey: "orbit.state").flatMap { try? JSONDecoder().decode(OrbitState.self, from: $0) }) ?? OrbitState()
        history = UserDefaults.standard.stringArray(forKey: "orbit.history") ?? []
    }
    func send(_ event: OrbitEvent) {
        state = engine.respond(to: event, state: state)
        history.insert(state.lastMessage, at: 0)
        history = Array(history.prefix(50))
        persist()
    }
    func setQuiet(_ value: Bool) { state.quietMode = value; persist() }
    func rename(_ value: String) { let name = value.trimmingCharacters(in: .whitespacesAndNewlines); state.name = name.isEmpty ? "Orbit" : String(name.prefix(40)); persist() }
    func reset() { state = OrbitState(); history = []; persist() }
    private func persist() { if let data = try? JSONEncoder().encode(state) { defaults.set(data, forKey: "orbit.state") }; defaults.set(history, forKey: "orbit.history") }
}

struct OrbitHome: View {
    @ObservedObject var model: OrbitModel
    @State private var name = ""
    @State private var confirmReset = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    var body: some View {
        TabView {
            NavigationStack {
                ScrollView {
                    VStack(spacing: 24) {
                        companion
                        VStack(spacing: 8) {
                            Text(model.state.name).font(.largeTitle.bold())
                            Text(model.state.lastMessage).font(.title3).multilineTextAlignment(.center)
                            Label(model.state.mood.rawValue.capitalized, systemImage: "sparkles").foregroundStyle(.secondary)
                            ProgressView(value: Double(model.state.energy), total: 100) { Text("Energy") } currentValueLabel: { Text("\(model.state.energy)%") }
                        }
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Interact").font(.headline)
                            action("Say hi", "hand.wave", .greeted)
                            action("Focus time", "moon", .focused)
                            action("I finished something", "checkmark.circle", .completed)
                            action("Wind down", "moon.stars", .evening)
                        }
                    }.frame(maxWidth: 520).padding(24).frame(maxWidth: .infinity)
                }.navigationTitle("Home")
            }.tabItem { Label("Home", systemImage: "circle.hexagongrid.fill") }
            NavigationStack {
                List {
                    if model.history.isEmpty { ContentUnavailableView("Nothing here yet", systemImage: "sparkles", description: Text("Interact with your companion to start building its history.")) }
                    else { ForEach(Array(model.history.enumerated()), id: \.offset) { item in Text(item.element) } }
                }.navigationTitle("Memory")
            }.tabItem { Label("Memory", systemImage: "clock") }
            NavigationStack {
                Form {
                    Section("Companion") {
                        TextField("Name", text: $name).onSubmit { model.rename(name) }
                        Button("Save name") { model.rename(name) }
                        Toggle("Quiet mode", isOn: Binding(get: { model.state.quietMode }, set: { model.setQuiet($0) }))
                        LabeledContent("Interactions", value: String(model.state.interactions))
                    }
                    Section("Privacy") { Text("Your companion state and history are stored on this device by this version."); Button("Reset companion", role: .destructive) { confirmReset = true } }
                }.navigationTitle("Settings").onAppear { name = model.state.name }.confirmationDialog("Reset companion and history?", isPresented: $confirmReset) { Button("Reset", role: .destructive) { model.reset(); name = model.state.name } }
            }.tabItem { Label("Settings", systemImage: "gearshape") }
        }
    }
    private var companion: some View {
        ZStack {
            Circle().fill(.indigo.gradient).frame(width: 156, height: 156).shadow(color: .indigo.opacity(0.3), radius: 20)
            HStack(spacing: 25) { Capsule().fill(.white).frame(width: 12, height: model.state.mood == .sleepy ? 4 : 24); Capsule().fill(.white).frame(width: 12, height: model.state.mood == .sleepy ? 4 : 24) }.offset(y: -10)
            Capsule().fill(.white.opacity(0.9)).frame(width: 24, height: 5).offset(y: 23)
        }.scaleEffect(model.state.mood == .cheerful ? 1.08 : 1).animation(reduceMotion ? nil : .spring(response: 0.4, dampingFraction: 0.5), value: model.state.mood).accessibilityLabel("\(model.state.name), \(model.state.mood.rawValue)")
    }
    private func action(_ title: String, _ icon: String, _ event: OrbitEvent) -> some View {
        Button { model.send(event) } label: { Label(title, systemImage: icon).frame(maxWidth: .infinity, alignment: .leading).padding(8) }.buttonStyle(.bordered)
    }
}
