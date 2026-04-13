import SwiftUI

struct WorkoutView: View {
    @EnvironmentObject var workoutStore: WorkoutStore
    @State private var selectedCategory: ExerciseCategory?
    @State private var selectedExercise: String?
    @State private var sets: [WorkoutSet] = []
    @State private var timerSeconds: Int = 0
    @State private var timerRunning: Bool = false
    @State private var timer: Timer?
    
    var filteredExercises: [(String, ExerciseCategory)] {
        if let category = selectedCategory {
            return sampleExercises.filter { $0.value == category }.map { ($0.key, $0.value) }
        }
        return sampleExercises.map { ($0.key, $0.value) }
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Timer Section
                    TimerSection(seconds: timerSeconds, isRunning: timerRunning, onToggle: toggleTimer, onReset: resetTimer)
                    
                    // Category Selection
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            CategoryButton(category: nil, selected: selectedCategory == nil) {
                                selectedCategory = nil
                            }
                            ForEach(ExerciseCategory.allCases, id: \.self) { category in
                                CategoryButton(category: category, selected: selectedCategory == category) {
                                    selectedCategory = category
                                }
                            }
                        }
                        .padding(.horizontal)
                    }
                    
                    // Exercise Selection
                    VStack(alignment: .leading, spacing: 12) {
                        Text("種目を選択")
                            .font(.headline)
                            .padding(.horizontal)
                        
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                            ForEach(filteredExercises, id: \.0) { name, category in
                                ExerciseButton(
                                    name: name,
                                    category: category,
                                    isSelected: selectedExercise == name
                                ) {
                                    selectedExercise = name
                                    if sets.isEmpty {
                                        sets.append(WorkoutSet())
                                    }
                                }
                            }
                        }
                        .padding(.horizontal)
                    }
                    
                    // Sets Input
                    if selectedExercise != nil {
                        SetsInputSection(sets: $sets)
                    }
                    
                    // Save Button
                    if selectedExercise != nil && !sets.isEmpty {
                        Button {
                            saveWorkout()
                        } label: {
                            Text("ワークアウトを保存")
                                .font(.headline)
                                .foregroundColor(.black)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color(hex: "C4FF00"))
                                .cornerRadius(16)
                        }
                        .padding(.horizontal)
                    }
                }
                .padding(.vertical)
                .padding(.bottom, 100)
            }
            .background(Color(hex: "0A0A0A"))
            .navigationTitle("記録")
            .navigationBarTitleDisplayMode(.large)
        }
    }
    
    func toggleTimer() {
        timerRunning.toggle()
        if timerRunning {
            timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
                timerSeconds += 1
            }
        } else {
            timer?.invalidate()
        }
    }
    
    func resetTimer() {
        timer?.invalidate()
        timerRunning = false
        timerSeconds = 0
    }
    
    func saveWorkout() {
        guard let exerciseName = selectedExercise,
              let category = sampleExercises[exerciseName] else { return }
        
        let exercise = Exercise(name: exerciseName, category: category, sets: sets)
        let workout = Workout(exercises: [exercise], duration: TimeInterval(timerSeconds))
        workoutStore.addWorkout(workout)
        
        // Reset
        selectedExercise = nil
        sets = []
        resetTimer()
    }
}

struct TimerSection: View {
    let seconds: Int
    let isRunning: Bool
    let onToggle: () -> Void
    let onReset: () -> Void
    
    var formattedTime: String {
        let mins = seconds / 60
        let secs = seconds % 60
        return String(format: "%02d:%02d", mins, secs)
    }
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("インターバル")
                    .font(.caption)
                    .foregroundColor(.gray)
                Text(formattedTime)
                    .font(.system(size: 36, weight: .bold, design: .monospaced))
            }
            
            Spacer()
            
            HStack(spacing: 12) {
                Button {
                    onReset()
                } label: {
                    Image(systemName: "arrow.counterclockwise")
                        .font(.title2)
                        .foregroundColor(.gray)
                        .frame(width: 50, height: 50)
                        .background(Color(hex: "2A2A2A"))
                        .clipShape(Circle())
                }
                
                Button {
                    onToggle()
                } label: {
                    Image(systemName: isRunning ? "pause.fill" : "play.fill")
                        .font(.title2)
                        .foregroundColor(.black)
                        .frame(width: 50, height: 50)
                        .background(Color(hex: "FF6B35"))
                        .clipShape(Circle())
                }
            }
        }
        .padding()
        .background(Color(hex: "1A1A1A"))
        .cornerRadius(16)
        .padding(.horizontal)
    }
}

struct CategoryButton: View {
    let category: ExerciseCategory?
    let selected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                if let cat = category {
                    Image(systemName: cat.icon)
                }
                Text(category?.rawValue ?? "すべて")
            }
            .font(.subheadline)
            .fontWeight(.medium)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(selected ? Color(hex: "FF6B35") : Color(hex: "2A2A2A"))
            .foregroundColor(selected ? .white : .gray)
            .cornerRadius(20)
        }
    }
}

struct ExerciseButton: View {
    let name: String
    let category: ExerciseCategory
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: category.icon)
                    .font(.title2)
                Text(name)
                    .font(.caption)
                    .lineLimit(2)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(isSelected ? Color(hex: "FF6B35").opacity(0.2) : Color(hex: "1A1A1A"))
            .foregroundColor(isSelected ? Color(hex: "FF6B35") : .white)
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(isSelected ? Color(hex: "FF6B35") : Color.clear, lineWidth: 2)
            )
        }
    }
}

struct SetsInputSection: View {
    @Binding var sets: [WorkoutSet]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("セット")
                    .font(.headline)
                Spacer()
                Button {
                    sets.append(WorkoutSet())
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .foregroundColor(Color(hex: "FF6B35"))
                }
            }
            .padding(.horizontal)
            
            ForEach(Array(sets.enumerated()), id: \.element.id) { index, set in
                SetInputRow(setNumber: index + 1, set: $sets[index]) {
                    sets.remove(at: index)
                }
            }
        }
    }
}

struct SetInputRow: View {
    let setNumber: Int
    @Binding var set: WorkoutSet
    let onDelete: () -> Void
    
    var body: some View {
        HStack(spacing: 12) {
            Text("\(setNumber)")
                .font(.headline)
                .frame(width: 30)
                .foregroundColor(.gray)
            
            HStack {
                TextField("0", value: $set.weight, format: .number)
                    .keyboardType(.decimalPad)
                    .multilineTextAlignment(.center)
                    .frame(width: 60)
                Text("kg")
                    .foregroundColor(.gray)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(Color(hex: "2A2A2A"))
            .cornerRadius(10)
            
            Text("x")
                .foregroundColor(.gray)
            
            HStack {
                TextField("0", value: $set.reps, format: .number)
                    .keyboardType(.numberPad)
                    .multilineTextAlignment(.center)
                    .frame(width: 40)
                Text("回")
                    .foregroundColor(.gray)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(Color(hex: "2A2A2A"))
            .cornerRadius(10)
            
            Button {
                set.isCompleted.toggle()
            } label: {
                Image(systemName: set.isCompleted ? "checkmark.circle.fill" : "circle")
                    .foregroundColor(set.isCompleted ? Color(hex: "C4FF00") : .gray)
                    .font(.title2)
            }
            
            Button(action: onDelete) {
                Image(systemName: "trash")
                    .foregroundColor(.red.opacity(0.7))
            }
        }
        .padding()
        .background(Color(hex: "1A1A1A"))
        .cornerRadius(16)
        .padding(.horizontal)
    }
}

#Preview {
    WorkoutView()
        .environmentObject(WorkoutStore())
        .preferredColorScheme(.dark)
}
