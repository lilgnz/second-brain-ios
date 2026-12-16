import SwiftUI

// MARK: - Bots (AI chat that builds apps on the go)
struct BotsView: View {
    @EnvironmentObject var store: BrainStore
    @State private var input = ""

    var body: some View {
        VStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 10) {
                    ForEach(store.chat) { msg in
                        HStack {
                            if msg.isUser { Spacer() }
                            Text(msg.text)
                                .padding(12)
                                .background(msg.isUser ? Color.blue : Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 14))
                                .foregroundStyle(msg.isUser ? .white : .primary)
                            if !msg.isUser { Spacer() }
                        }
                    }
                }
                .padding()
            }
            VStack(alignment: .leading, spacing: 8) {
                Text("Try:  “Add a workout app and call it Heavy”").font(.caption).foregroundStyle(.secondary)
                Text("Try:  “Add a food log app”").font(.caption).foregroundStyle(.secondary)
                HStack {
                    TextField("Ask your Brain…", text: $input)
                        .textFieldStyle(.roundedBorder)
                    Button("Send") {
                        guard !input.isEmpty else { return }
                        store.handleBotCommand(input); input = ""
                    }
                    .buttonStyle(.borderedProminent)
                }
            }
            .padding()
        }
        .navigationTitle("Bots")
    }
}

// MARK: - Workout (the AI-built app from the video: "Heavy")
struct WorkoutView: View {
    @EnvironmentObject var store: BrainStore
    @State private var restSeconds = 90
    @State private var restRunning = false
    @State private var newExercise = ""
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        List {
            Section("Afternoon Workout") {
                Text("Started just now · Log each set as you finish it.")
                    .font(.subheadline).foregroundStyle(.secondary)
            }
            ForEach($store.exercises) { $ex in
                Section(ex.name) {
                    ForEach($ex.sets) { $set in
                        HStack {
                            Stepper("Reps: \(set.reps)", value: $set.reps, in: 1...50)
                            Spacer()
                            Button(set.done ? "Done" : "Log set") {
                                set.done.toggle()
                                restSeconds = 90; restRunning = true
                            }
                            .buttonStyle(.bordered)
                            .tint(set.done ? .green : .blue)
                        }
                    }
                    Button("Add Set") {
                        ex.sets.append(WorkoutSet(reps: 10, weightKg: 0))
                    }
                }
            }
            Section("Rest timer") {
                Text(restTime).font(.largeTitle).fontWeight(.bold).monospacedDigit()
                HStack {
                    Button(restRunning ? "Pause" : "Start 1:30") { restRunning.toggle() }
                        .buttonStyle(.borderedProminent)
                    Button("Reset") { restSeconds = 90; restRunning = false }
                        .buttonStyle(.bordered)
                }
            }
            Section("Add Exercise") {
                HStack {
                    TextField("Exercise name — e.g. Squat", text: $newExercise)
                    Button("Add") {
                        guard !newExercise.isEmpty else { return }
                        store.exercises.append(WorkoutExercise(name: newExercise)); newExercise = ""
                    }
                }
            }
            Section {
                Button("Discard Workout", role: .destructive) {
                    store.exercises = [WorkoutExercise(name: "Pull Up", sets: [WorkoutSet(reps: 8, weightKg: 0)])]
                }
            }
        }
        .navigationTitle("Workout")
        .onReceive(timer) { _ in
            if restRunning && restSeconds > 0 { restSeconds -= 1 }
            if restSeconds == 0 { restRunning = false }
        }
    }

    private var restTime: String {
        String(format: "%d:%02d", restSeconds / 60, restSeconds % 60)
    }
}

struct FoodLogView: View {
    @EnvironmentObject var store: BrainStore
    @State private var meal = ""
    var body: some View {
        List {
            Section("Log a meal") {
                HStack {
                    TextField("What did you eat?", text: $meal)
                    Button("Log") {
                        guard !meal.isEmpty else { return }
                        store.foodLog.append(meal); meal = ""
                    }
                }
            }
            ForEach(store.foodLog, id: \.self) { Text($0) }
        }
        .navigationTitle("Food Log")
    }
}

// MARK: - Focus (Pomodoro)
struct FocusView: View {
    @State private var seconds = 25 * 60
    @State private var running = false
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        VStack(spacing: 24) {
            Text("Focus").font(.title).fontWeight(.bold)
            Text(String(format: "%d:%02d", seconds / 60, seconds % 60))
                .font(.system(size: 64, weight: .light)).monospacedDigit()
            Text("One thing. No phone, no tabs.").foregroundStyle(.secondary)
            HStack(spacing: 16) {
                Button(running ? "Pause" : "Start") { running.toggle() }
                    .buttonStyle(.borderedProminent)
                Button("Reset") { seconds = 25 * 60; running = false }
                    .buttonStyle(.bordered)
            }
            Spacer()
        }
        .padding()
        .navigationTitle("Focus")
        .onReceive(timer) { _ in
            if running && seconds > 0 { seconds -= 1 }
            if seconds == 0 { running = false }
        }
    }
}

// MARK: - Day Log
struct DayLogView: View {
    @EnvironmentObject var store: BrainStore
    @State private var entry = ""
    var body: some View {
        List {
            Section("Log this moment") {
                HStack {
                    TextField("What just happened?", text: $entry)
                    Button("Log") {
                        guard !entry.isEmpty else { return }
                        store.dayLog.append(DayLogEntry(text: entry)); entry = ""
                    }
                }
            }
            Section("Today") {
                ForEach(store.dayLog) { item in
                    VStack(alignment: .leading) {
                        Text(item.text)
                        Text(item.time, style: .time).font(.caption).foregroundStyle(.secondary)
                    }
                }
                .onDelete { store.dayLog.remove(atOffsets: $0) }
            }
        }
        .navigationTitle("Day Log")
    }
}

// MARK: - Voice Memos (placeholder UI — real recording uses AVAudioRecorder, see README)
struct VoiceMemosView: View {
    @State private var memos = ["Idea for ep 3 — Brahmarakshasa", "Workout note — pull ups felt easy"]
    @State private var isRecording = false
    var body: some View {
        List {
            Button(isRecording ? "Stop recording" : "Record a memo") {
                isRecording.toggle()
            }
            .buttonStyle(.borderedProminent)
            .tint(isRecording ? .red : .blue)
            ForEach(memos, id: \.self) { memo in
                Label(memo, systemImage: "waveform")
            }
            Text("Recording is wired in Xcode with AVAudioRecorder (microphone permission in Info.plist is already included). This build ships the UI + list; enable the recorder in the README step 4.")
                .font(.caption).foregroundStyle(.secondary)
        }
        .navigationTitle("Voice Memos")
    }
}

// MARK: - Server (your own server, like Jake's Linux desktop)
struct ServerView: View {
    @EnvironmentObject var store: BrainStore
    var body: some View {
        List {
            Section("Local server") {
                Label("Status: Online (on-device)", systemImage: "checkmark.circle.fill")
                Label("Host: This iPhone — local-first", systemImage: "iphone")
                Label("Sync: Off — your data stays yours", systemImage: "lock.fill")
            }
            Section("Brain API") {
                Text("Friends connect to your Brain API with a key you share. You choose what leaves this device.")
                    .font(.subheadline).foregroundStyle(.secondary)
                Button("Copy my Brain API key") {}
            }
            Text("Jake hosts his Second Brain on his own Linux desktop. On iPhone the same idea is: data lives on-device first, sync is opt-in, never required.")
                .font(.caption).foregroundStyle(.secondary)
        }
        .navigationTitle("Server")
    }
}

// MARK: - Settings
struct SettingsView: View {
    @EnvironmentObject var store: BrainStore
    var body: some View {
        List {
            Section("Privacy") {
                Toggle("Local-first — keep data on this device", isOn: $store.localOnly)
                Toggle("Touch grass reminder (5pm daily)", isOn: $store.touchGrassReminder)
                    .onChange(of: store.touchGrassReminder) { on in
                        if on { NotificationManager.shared.scheduleTouchGrassReminder() }
                    }
            }
            Section("About") {
                Text("Second Brain v1.0 — one app with all your apps. Built from the Jake Beau 'ULTIMATE Second Brain' video, rebuilt from scratch in SwiftUI.")
                    .font(.subheadline).foregroundStyle(.secondary)
                Text("Bundle ID: com.gnanesh.secondbrain").font(.caption).foregroundStyle(.secondary)
            }
        }
        .navigationTitle("Settings")
    }
}
