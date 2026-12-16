import SwiftUI

// MARK: - Graph (your own Obsidian)
// Nodes are your categories; tapping a node shows its linked notes.
struct GraphView: View {
    @EnvironmentObject var store: BrainStore
    @State private var selectedCategory: String? = "Goals"

    private let categories = ["Music", "Videos", "Journal", "Calendar", "People", "Goals", "Pictures", "Notes", "Books", "Fitness"]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Your brain, visualised. Every note is linked to the things it relates to — nothing lives in a silo.")
                    .font(.subheadline).foregroundStyle(.secondary)
                // Simple node map: centre node + category nodes around it
                ZStack {
                    RoundedRectangle(cornerRadius: 20, fill: Color(.secondarySystemBackground))
                        .frame(height: 300)
                    ForEach(Array(categories.enumerated()), id: \.element) { i, cat in
                        let angle = Double(i) / Double(categories.count) * 2 * .pi
                        let x = cos(angle) * 110
                        let y = sin(angle) * 105
                        Button(cat) { selectedCategory = cat }
                            .font(.caption).fontWeight(.semibold)
                            .padding(.horizontal, 10).padding(.vertical, 6)
                            .background(selectedCategory == cat ? Color.blue : Color(.tertiarySystemBackground), in: Capsule())
                            .foregroundStyle(selectedCategory == cat ? .white : .primary)
                            .offset(x: x, y: y)
                    }
                    Text("YOU")
                        .font(.caption).fontWeight(.bold)
                        .frame(width: 56, height: 56)
                        .background(Color.blue, in: Circle())
                        .foregroundStyle(.white)
                }
                if let cat = selectedCategory {
                    Text(cat).font(.title3).fontWeight(.bold)
                    let linked = store.notes.filter { $0.category == cat }
                    if linked.isEmpty {
                        Text("No notes in \(cat) yet. Add one in Notes and pick this category.")
                            .font(.subheadline).foregroundStyle(.secondary)
                    } else {
                        ForEach(linked) { note in
                            VStack(alignment: .leading, spacing: 4) {
                                Text(note.title).fontWeight(.semibold)
                                Text(note.body).font(.subheadline).foregroundStyle(.secondary)
                            }
                            .padding().frame(maxWidth: .infinity, alignment: .leading)
                            .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 12))
                        }
                    }
                }
            }
            .padding()
        }
        .navigationTitle("Graph")
    }
}

// MARK: - Calendar
struct CalendarView: View {
    @EnvironmentObject var store: BrainStore
    @State private var date = Date()
    @State private var newEvent = ""

    var body: some View {
        List {
            DatePicker("Pick a day", selection: $date, displayedComponents: .date)
                .datePickerStyle(.graphical)
            Section("Today") {
                ForEach(store.tasks.filter { !$0.done }) { task in
                    Text(task.title)
                }
            }
            Section("Add event / task") {
                HStack {
                    TextField("New task for this day", text: $newEvent)
                    Button("Add") {
                        guard !newEvent.isEmpty else { return }
                        store.tasks.append(TaskItem(title: newEvent))
                        newEvent = ""
                    }
                }
            }
        }
        .navigationTitle("Calendar")
    }
}

// MARK: - Tasks
struct TasksView: View {
    @EnvironmentObject var store: BrainStore
    @State private var newTask = ""

    var body: some View {
        List {
            Section("Add") {
                HStack {
                    TextField("New task", text: $newTask)
                    Button("Add") {
                        guard !newTask.isEmpty else { return }
                        store.tasks.append(TaskItem(title: newTask)); newTask = ""
                    }
                }
            }
            Section("Today") {
                ForEach($store.tasks) { $task in
                    HStack {
                        Button { task.done.toggle() } label: {
                            Image(systemName: task.done ? "checkmark.circle.fill" : "circle")
                                .foregroundStyle(task.done ? .green : .secondary)
                        }
                        Text(task.title).strikethrough(task.done)
                    }
                }
                .onDelete { store.tasks.remove(atOffsets: $0) }
            }
        }
        .navigationTitle("Tasks")
    }
}

// MARK: - Habits
struct HabitsView: View {
    @EnvironmentObject var store: BrainStore
    @State private var newHabit = ""

    var body: some View {
        List {
            ForEach($store.habits) { $habit in
                HStack {
                    VStack(alignment: .leading) {
                        Text(habit.name).fontWeight(.semibold)
                        Text("\(habit.streak) day streak").font(.caption).foregroundStyle(.secondary)
                    }
                    Spacer()
                    Button(habit.doneToday ? "Done" : "Mark done") {
                        if !habit.doneToday { habit.streak += 1 }
                        habit.doneToday.toggle()
                    }
                    .buttonStyle(.bordered)
                    .tint(habit.doneToday ? .green : .blue)
                }
            }
            Section("Add habit") {
                HStack {
                    TextField("New habit", text: $newHabit)
                    Button("Add") {
                        guard !newHabit.isEmpty else { return }
                        store.habits.append(HabitItem(name: newHabit)); newHabit = ""
                    }
                }
            }
        }
        .navigationTitle("Habits")
    }
}

// MARK: - Weather (customisable, with Family)
struct WeatherView: View {
    @EnvironmentObject var store: BrainStore
    @State private var newName = ""
    @State private var newCity = ""

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Madanapalle").font(.title).fontWeight(.bold)
                    Text("29°  Sunny").font(.largeTitle).fontWeight(.light)
                    Text("Today: sunny, light wind. Good day to touch grass.").font(.subheadline).foregroundStyle(.secondary)
                }
                .padding().frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.blue.opacity(0.15), in: RoundedRectangle(cornerRadius: 16))

                Text("Family").font(.headline)
                ForEach(store.familyWeather) { fam in
                    HStack {
                        VStack(alignment: .leading) {
                            Text(fam.name).fontWeight(.semibold)
                            Text(fam.city).font(.subheadline).foregroundStyle(.secondary)
                        }
                        Spacer()
                        Text("\(fam.tempC)°  \(fam.condition)").fontWeight(.medium)
                    }
                    .padding().background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 12))
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("Add family to weather").font(.headline)
                    TextField("Name — e.g. Mom & Dad", text: $newName)
                    TextField("City — e.g. Chicago", text: $newCity)
                    Button("Add to Family") {
                        guard !newName.isEmpty, !newCity.isEmpty else { return }
                        store.familyWeather.append(FamilyWeather(name: newName, city: newCity, tempC: 20, condition: "Cloudy"))
                        newName = ""; newCity = ""
                    }
                    .buttonStyle(.borderedProminent)
                }
                .padding().background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 16))
                Text("Weather is shown for your home and your family, in one place — the point Jake makes in the video.")
                    .font(.caption).foregroundStyle(.secondary)
            }
            .padding()
        }
        .navigationTitle("Weather")
    }
}

// MARK: - Notes
struct NotesView: View {
    @EnvironmentObject var store: BrainStore
    @State private var title = ""
    @State private var bodyText = ""
    @State private var category = "Notes"
    private let categories = ["Music", "Videos", "Journal", "Calendar", "People", "Goals", "Pictures", "Notes", "Books", "Fitness"]

    var body: some View {
        List {
            Section("New note") {
                TextField("Title", text: $title)
                TextField("Write it down", text: $bodyText)
                Picker("Category", selection: $category) {
                    ForEach(categories, id: \.self) { Text($0) }
                }
                Button("Save note") {
                    guard !title.isEmpty else { return }
                    store.notes.append(NoteItem(title: title, body: bodyText, category: category))
                    title = ""; bodyText = ""
                }
                .buttonStyle(.borderedProminent)
            }
            Section("All notes") {
                ForEach(store.notes) { note in
                    VStack(alignment: .leading, spacing: 4) {
                        Text(note.title).fontWeight(.semibold)
                        Text(note.body).font(.subheadline).foregroundStyle(.secondary)
                        Text(note.category).font(.caption).foregroundStyle(.blue)
                    }
                }
                .onDelete { store.notes.remove(atOffsets: $0) }
            }
        }
        .navigationTitle("Notes")
    }
}

// MARK: - People
struct PeopleView: View {
    @EnvironmentObject var store: BrainStore
    @State private var name = ""
    @State private var relation = "Friend"
    @State private var city = ""

    var body: some View {
        List {
            Section("Add person") {
                TextField("Name", text: $name)
                TextField("Relation", text: $relation)
                TextField("City", text: $city)
                Button("Add person") {
                    guard !name.isEmpty else { return }
                    store.people.append(PersonItem(name: name, relation: relation, city: city))
                    name = ""; city = ""
                }
            }
            Section("People") {
                ForEach(store.people) { p in
                    VStack(alignment: .leading) {
                        Text(p.name).fontWeight(.semibold)
                        Text("\(p.relation) · \(p.city)").font(.subheadline).foregroundStyle(.secondary)
                    }
                }
                .onDelete { store.people.remove(atOffsets: $0) }
            }
        }
        .navigationTitle("People")
    }
}

// MARK: - Files / Saved / Deals (simple, local lists)
struct FilesView: View {
    var body: some View {
        List {
            Label("Second Brain intro.pdf", systemImage: "doc.fill")
            Label("Chudail script.docx", systemImage: "doc.fill")
            Label("Workout plan.pdf", systemImage: "doc.fill")
            Text("Files are stored on-device. Add real files in the Files app integration step in Xcode (see README).")
                .font(.caption).foregroundStyle(.secondary)
        }
        .navigationTitle("Files")
    }
}

struct SavedView: View {
    @EnvironmentObject var store: BrainStore
    @State private var title = ""
    var body: some View {
        List {
            Section("Save something") {
                HStack {
                    TextField("Title to save", text: $title)
                    Button("Save") {
                        guard !title.isEmpty else { return }
                        store.saved.append(SavedItem(title: title, source: "Manual")); title = ""
                    }
                }
            }
            ForEach(store.saved) { item in
                VStack(alignment: .leading) {
                    Text(item.title).fontWeight(.semibold)
                    Text(item.source).font(.caption).foregroundStyle(.secondary)
                }
            }
            .onDelete { store.saved.remove(atOffsets: $0) }
        }
        .navigationTitle("Saved")
    }
}

struct DealsView: View {
    var body: some View {
        List {
            Text("No deals tracked yet. Add a deal you are watching and its price here in v1.1.")
                .foregroundStyle(.secondary)
        }
        .navigationTitle("Deals")
    }
}
