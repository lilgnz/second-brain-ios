import SwiftUI

// Home screen — the grid from the video. One app, all your apps.
struct ContentView: View {
    @EnvironmentObject var store: BrainStore
    @State private var selected: BrainAppID?
    @State private var search = ""

    private var apps: [BrainAppID] {
        store.enabledApps.filter { search.isEmpty || $0.title.localizedCaseInsensitiveContains(search) }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    header
                    searchBar
                    todayCard
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 78), spacing: 14)], spacing: 14) {
                        ForEach(apps) { app in
                            Button { selected = app } label: {
                                VStack(spacing: 8) {
                                    ZStack {
                                        RoundedRectangle(cornerRadius: 18, fill: Color(.secondarySystemBackground))
                                            .frame(width: 72, height: 72)
                                        Image(systemName: app.systemImage)
                                            .font(.system(size: 26))
                                            .foregroundStyle(app.tint)
                                    }
                                    Text(app.title)
                                        .font(.caption)
                                        .fontWeight(.medium)
                                        .foregroundStyle(.primary)
                                        .lineLimit(1)
                                }
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    brainAPICard
                }
                .padding()
            }
            .navigationTitle("Second Brain")
            .navigationBarTitleDisplayMode(.large)
            .navigationDestination(item: $selected) { app in
                destination(for: app)
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(Date(), style: .date)
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Text("Everything you are,\nin one place.")
                .font(.title2)
                .fontWeight(.bold)
        }
    }

    private var searchBar: some View {
        HStack {
            Image(systemName: "magnifyingglass").foregroundStyle(.secondary)
            TextField("Search your brain", text: $search)
        }
        .padding(10)
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 12))
    }

    private var todayCard: some View {
        HStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Today").font(.caption).foregroundStyle(.secondary)
                Text("\(store.tasks.filter { !$0.done }.count) tasks left")
                    .font(.headline)
                Text("\(store.habits.filter { $0.doneToday }.count)/\(store.habits.count) habits done")
                    .font(.subheadline).foregroundStyle(.secondary)
            }
            Spacer()
            Image(systemName: "brain.head.profile").font(.largeTitle).foregroundStyle(.blue)
        }
        .padding()
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 16))
    }

    private var brainAPICard: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Brain API").font(.headline)
            Text("Your brain has an API. Connect a friend's Second Brain and share notes, people and goals — you control what is shared.")
                .font(.subheadline).foregroundStyle(.secondary)
        }
        .padding()
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 16))
    }

    @ViewBuilder
    private func destination(for app: BrainAppID) -> some View {
        switch app {
        case .graph: GraphView()
        case .calendar: CalendarView()
        case .tasks: TasksView()
        case .habits: HabitsView()
        case .weather: WeatherView()
        case .files: FilesView()
        case .notes: NotesView()
        case .deals: DealsView()
        case .people: PeopleView()
        case .saved: SavedView()
        case .voiceMemos: VoiceMemosView()
        case .focus: FocusView()
        case .dayLog: DayLogView()
        case .bots: BotsView()
        case .server: ServerView()
        case .settings: SettingsView()
        case .workout: WorkoutView()
        case .foodLog: FoodLogView()
        }
    }
}
