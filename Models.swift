import SwiftUI
import Combine

// MARK: - App catalogue (the 16 apps from the video)

enum BrainAppID: String, CaseIterable, Identifiable, Codable {
    case graph, calendar, tasks, habits, weather, files, notes, deals
    case people, saved, voiceMemos, focus, dayLog, bots, server, settings
    // Apps the AI builds on the go (e.g. Workout / Heavy, Food Log)
    case workout, foodLog

    var id: String { rawValue }

    var title: String {
        switch self {
        case .graph: return "Graph"
        case .calendar: return "Calendar"
        case .tasks: return "Tasks"
        case .habits: return "Habits"
        case .weather: return "Weather"
        case .files: return "Files"
        case .notes: return "Notes"
        case .deals: return "Deals"
        case .people: return "People"
        case .saved: return "Saved"
        case .voiceMemos: return "Voice Memos"
        case .focus: return "Focus"
        case .dayLog: return "Day Log"
        case .bots: return "Bots"
        case .server: return "Server"
        case .settings: return "Settings"
        case .workout: return "Workout"
        case .foodLog: return "Food Log"
        }
    }

    var systemImage: String {
        switch self {
        case .graph: return "point.3.connected.trianglepath.dotted"
        case .calendar: return "calendar"
        case .tasks: return "checklist"
        case .habits: return "repeat"
        case .weather: return "cloud.sun.fill"
        case .files: return "folder.fill"
        case .notes: return "note.text"
        case .deals: return "tag.fill"
        case .people: return "person.2.fill"
        case .saved: return "bookmark.fill"
        case .voiceMemos: return "waveform"
        case .focus: return "timer"
        case .dayLog: return "book.pages.fill"
        case .bots: return "brain.head.profile"
        case .server: return "server.rack"
        case .settings: return "gearshape.fill"
        case .workout: return "dumbbell.fill"
        case .foodLog: return "fork.knife"
        }
    }

    var tint: Color {
        switch self {
        case .graph: return .purple
        case .calendar: return .red
        case .tasks: return .blue
        case .habits: return .green
        case .weather: return .cyan
        case .files: return .orange
        case .notes: return .yellow
        case .deals: return .pink
        case .people: return .teal
        case .saved: return .indigo
        case .voiceMemos: return .red
        case .focus: return .mint
        case .dayLog: return .brown
        case .bots: return .blue
        case .server: return .gray
        case .settings: return .gray
        case .workout: return .orange
        case .foodLog: return .green
        }
    }

    /// The 16 built-in apps, in the order shown in the video.
    static var builtIn: [BrainAppID] {
        [.graph, .calendar, .tasks, .habits, .weather, .files, .notes, .deals,
         .people, .saved, .voiceMemos, .focus, .dayLog, .bots, .server, .settings]
    }
}

// MARK: - Data models (all Codable, stored locally as JSON)

struct TaskItem: Identifiable, Codable, Equatable {
    var id = UUID()
    var title: String
    var done: Bool = false
    var dueToday: Bool = true
}

struct HabitItem: Identifiable, Codable, Equatable {
    var id = UUID()
    var name: String
    var streak: Int = 0
    var doneToday: Bool = false
}

struct NoteItem: Identifiable, Codable, Equatable {
    var id = UUID()
    var title: String
    var body: String
    var category: String // Music, Videos, Journal, People, Goals, Books, Fitness...
    var createdAt = Date()
}

struct PersonItem: Identifiable, Codable, Equatable {
    var id = UUID()
    var name: String
    var relation: String // Family, Friend, etc.
    var city: String
}

struct FamilyWeather: Identifiable, Codable, Equatable {
    var id = UUID()
    var name: String // e.g. "Mom & Dad"
    var city: String // e.g. "Chicago"
    var tempC: Int
    var condition: String // Sunny, Cloudy, Rain
}

struct SavedItem: Identifiable, Codable, Equatable {
    var id = UUID()
    var title: String
    var source: String // YouTube, Instagram, Article...
    var url: String = ""
}

struct DayLogEntry: Identifiable, Codable, Equatable {
    var id = UUID()
    var time = Date()
    var text: String
}

struct WorkoutSet: Identifiable, Codable, Equatable {
    var id = UUID()
    var reps: Int
    var weightKg: Double
    var done: Bool = false
}

struct WorkoutExercise: Identifiable, Codable, Equatable {
    var id = UUID()
    var name: String
    var sets: [WorkoutSet] = [WorkoutSet(reps: 10, weightKg: 0)]
}

struct ChatMessage: Identifiable, Codable, Equatable {
    var id = UUID()
    var text: String
    var isUser: Bool
    var time = Date()
}

// MARK: - Store (local-first)

final class BrainStore: ObservableObject {
    @Published var tasks: [TaskItem] = [
        TaskItem(title: "Review today's notes"),
        TaskItem(title: "Log workout"),
        TaskItem(title: "Call Mom")
    ]
    @Published var habits: [HabitItem] = [
        HabitItem(name: "Workout", streak: 12),
        HabitItem(name: "Read 20 pages", streak: 7),
        HabitItem(name: "Touch grass", streak: 4)
    ]
    @Published var notes: [NoteItem] = [
        NoteItem(title: "Second Brain idea", body: "One app with all my apps. Graph first, everything linked.", category: "Goals"),
        NoteItem(title: "Chudail research", body: "Folklore notes for Indian Iceberg ep 1.", category: "Videos")
    ]
    @Published var people: [PersonItem] = [
        PersonItem(name: "Mom & Dad", relation: "Family", city: "Madanapalle"),
        PersonItem(name: "Kalpana", relation: "Family", city: "Madanapalle")
    ]
    @Published var familyWeather: [FamilyWeather] = [
        FamilyWeather(name: "Mom & Dad", city: "Chicago", tempC: 16, condition: "Cloudy"),
        FamilyWeather(name: "Home", city: "Madanapalle", tempC: 29, condition: "Sunny")
    ]
    @Published var saved: [SavedItem] = [
        SavedItem(title: "I Built the ULTIMATE Second Brain", source: "YouTube"),
        SavedItem(title: "50 sites every video editor must know", source: "Instagram")
    ]
    @Published var dayLog: [DayLogEntry] = [
        DayLogEntry(text: "Morning: planned the Second Brain build")
    ]
    @Published var exercises: [WorkoutExercise] = [
        WorkoutExercise(name: "Pull Up", sets: [WorkoutSet(reps: 8, weightKg: 0), WorkoutSet(reps: 8, weightKg: 0)])
    ]
    @Published var foodLog: [String] = []
    @Published var chat: [ChatMessage] = [
        ChatMessage(text: "Hi, I'm your Brain. Tell me what app to add, or what to log — e.g. 'Add a workout app and call it Heavy'.", isUser: false)
    ]

    /// Apps the user has unlocked. Built-ins are always there; AI-built apps are added here.
    @Published var enabledApps: [BrainAppID] = BrainAppID.builtIn

    @Published var localOnly = true
    @Published var touchGrassReminder = true

    // MARK: AI builder — the "add an app on the go" feature from the video
    func handleBotCommand(_ text: String) {
        chat.append(ChatMessage(text: text, isUser: true))
        let lower = text.lowercased()
        if lower.contains("workout") {
            if !enabledApps.contains(.workout) { enabledApps.append(.workout) }
            chat.append(ChatMessage(text: "Done — I added the Workout app (Heavy). Open it from the home grid to log a workout: Pull Up is already in there, with sets, reps and a 1:30 rest timer.", isUser: false))
        } else if lower.contains("food") {
            if !enabledApps.contains(.foodLog) { enabledApps.append(.foodLog) }
            chat.append(ChatMessage(text: "Done — I added the Food Log app. Open it from the home grid to log meals.", isUser: false))
        } else if lower.contains("touch grass") || lower.contains("reminder") {
            touchGrassReminder = true
            chat.append(ChatMessage(text: "Done — Touch grass reminder is on. I'll remind you daily.", isUser: false))
        } else {
            chat.append(ChatMessage(text: "Got it. I can add apps like Workout or Food Log, log a task, or add a note. Try: 'Add a workout app'.", isUser: false))
        }
    }

    // MARK: Persistence — local JSON in Documents, no cloud
    private var fileURL: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("second-brain.json")
    }
}
