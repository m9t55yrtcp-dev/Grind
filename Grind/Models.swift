import Foundation

struct WorkoutSet: Identifiable, Codable {
    let id: UUID
    var weight: Double
    var reps: Int
    var isCompleted: Bool
    
    init(id: UUID = UUID(), weight: Double = 0, reps: Int = 0, isCompleted: Bool = false) {
        self.id = id
        self.weight = weight
        self.reps = reps
        self.isCompleted = isCompleted
    }
}

struct Exercise: Identifiable, Codable {
    let id: UUID
    let name: String
    let category: ExerciseCategory
    var sets: [WorkoutSet]
    
    init(id: UUID = UUID(), name: String, category: ExerciseCategory, sets: [WorkoutSet] = []) {
        self.id = id
        self.name = name
        self.category = category
        self.sets = sets
    }
}

enum ExerciseCategory: String, Codable, CaseIterable {
    case chest = "胸"
    case back = "背中"
    case shoulder = "肩"
    case arm = "腕"
    case leg = "脚"
    case abs = "腹"
    
    var icon: String {
        switch self {
        case .chest: return "figure.strengthtraining.traditional"
        case .back: return "figure.rowing"
        case .shoulder: return "figure.boxing"
        case .arm: return "figure.arms.open"
        case .leg: return "figure.run"
        case .abs: return "figure.core.training"
        }
    }
    
    var color: String {
        switch self {
        case .chest: return "orange"
        case .back: return "blue"
        case .shoulder: return "purple"
        case .arm: return "red"
        case .leg: return "green"
        case .abs: return "yellow"
        }
    }
}

struct Workout: Identifiable, Codable {
    let id: UUID
    let date: Date
    var exercises: [Exercise]
    var duration: TimeInterval
    
    init(id: UUID = UUID(), date: Date = Date(), exercises: [Exercise] = [], duration: TimeInterval = 0) {
        self.id = id
        self.date = date
        self.exercises = exercises
        self.duration = duration
    }
    
    var totalVolume: Double {
        exercises.reduce(0) { total, exercise in
            total + exercise.sets.reduce(0) { $0 + ($1.weight * Double($1.reps)) }
        }
    }
    
    var totalSets: Int {
        exercises.reduce(0) { $0 + $1.sets.count }
    }
}

class WorkoutStore: ObservableObject {
    @Published var workouts: [Workout] = []
    @Published var currentWorkout: Workout?
    
    private let saveKey = "SavedWorkouts"
    
    init() {
        loadWorkouts()
    }
    
    func loadWorkouts() {
        if let data = UserDefaults.standard.data(forKey: saveKey),
           let decoded = try? JSONDecoder().decode([Workout].self, from: data) {
            workouts = decoded
        }
    }
    
    func saveWorkouts() {
        if let encoded = try? JSONEncoder().encode(workouts) {
            UserDefaults.standard.set(encoded, forKey: saveKey)
        }
    }
    
    func addWorkout(_ workout: Workout) {
        workouts.insert(workout, at: 0)
        saveWorkouts()
    }
    
    func startNewWorkout() {
        currentWorkout = Workout()
    }
    
    func finishWorkout() {
        if let workout = currentWorkout {
            addWorkout(workout)
            currentWorkout = nil
        }
    }
    
    var streak: Int {
        var count = 0
        let calendar = Calendar.current
        var currentDate = Date()
        
        for _ in 0..<365 {
            if workouts.contains(where: { calendar.isDate($0.date, inSameDayAs: currentDate) }) {
                count += 1
                currentDate = calendar.date(byAdding: .day, value: -1, to: currentDate)!
            } else {
                break
            }
        }
        return count
    }
    
    var thisWeekCount: Int {
        let calendar = Calendar.current
        let startOfWeek = calendar.date(from: calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: Date()))!
        return workouts.filter { $0.date >= startOfWeek }.count
    }
    
    func workoutsForDate(_ date: Date) -> [Workout] {
        let calendar = Calendar.current
        return workouts.filter { calendar.isDate($0.date, inSameDayAs: date) }
    }
}

let sampleExercises: [String: ExerciseCategory] = [
    "ベンチプレス": .chest,
    "インクラインダンベルプレス": .chest,
    "チェストフライ": .chest,
    "デッドリフト": .back,
    "ラットプルダウン": .back,
    "ベントオーバーロウ": .back,
    "ショルダープレス": .shoulder,
    "サイドレイズ": .shoulder,
    "フロントレイズ": .shoulder,
    "バーベルカール": .arm,
    "トライセプスエクステンション": .arm,
    "ハンマーカール": .arm,
    "スクワット": .leg,
    "レッグプレス": .leg,
    "レッグカール": .leg,
    "クランチ": .abs,
    "レッグレイズ": .abs,
    "プランク": .abs
]
