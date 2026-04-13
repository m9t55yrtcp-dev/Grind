import SwiftUI

struct HistoryView: View {
    @EnvironmentObject var workoutStore: WorkoutStore
    @State private var selectedDate: Date = Date()
    @State private var currentMonth: Date = Date()
    
    private let calendar = Calendar.current
    
    var daysInMonth: [Date] {
        let range = calendar.range(of: .day, in: .month, for: currentMonth)!
        let firstDay = calendar.date(from: calendar.dateComponents([.year, .month], from: currentMonth))!
        return range.compactMap { calendar.date(byAdding: .day, value: $0 - 1, to: firstDay) }
    }
    
    var firstWeekday: Int {
        let firstDay = calendar.date(from: calendar.dateComponents([.year, .month], from: currentMonth))!
        return calendar.component(.weekday, from: firstDay) - 1
    }
    
    var monthYearString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy年 M月"
        formatter.locale = Locale(identifier: "ja_JP")
        return formatter.string(from: currentMonth)
    }
    
    var selectedWorkouts: [Workout] {
        workoutStore.workoutsForDate(selectedDate)
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Month Navigation
                    HStack {
                        Button {
                            withAnimation {
                                currentMonth = calendar.date(byAdding: .month, value: -1, to: currentMonth)!
                            }
                        } label: {
                            Image(systemName: "chevron.left")
                                .foregroundColor(Color(hex: "FF6B35"))
                                .padding(10)
                                .background(Color(hex: "2A2A2A"))
                                .clipShape(Circle())
                        }
                        
                        Spacer()
                        
                        Text(monthYearString)
                            .font(.headline)
                        
                        Spacer()
                        
                        Button {
                            withAnimation {
                                currentMonth = calendar.date(byAdding: .month, value: 1, to: currentMonth)!
                            }
                        } label: {
                            Image(systemName: "chevron.right")
                                .foregroundColor(Color(hex: "FF6B35"))
                                .padding(10)
                                .background(Color(hex: "2A2A2A"))
                                .clipShape(Circle())
                        }
                    }
                    .padding(.horizontal)
                    
                    // Calendar Grid
                    CalendarGridView(
                        daysInMonth: daysInMonth,
                        firstWeekday: firstWeekday,
                        selectedDate: $selectedDate,
                        workoutStore: workoutStore
                    )
                    
                    // Selected Day Workouts
                    VStack(alignment: .leading, spacing: 12) {
                        Text(formattedSelectedDate)
                            .font(.headline)
                            .padding(.horizontal)
                        
                        if selectedWorkouts.isEmpty {
                            VStack(spacing: 12) {
                                Image(systemName: "figure.cooldown")
                                    .font(.largeTitle)
                                    .foregroundColor(.gray)
                                Text("この日のワークアウトはありません")
                                    .foregroundColor(.gray)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 40)
                            .background(Color(hex: "1A1A1A"))
                            .cornerRadius(16)
                            .padding(.horizontal)
                        } else {
                            ForEach(selectedWorkouts) { workout in
                                WorkoutDetailCard(workout: workout)
                            }
                        }
                    }
                }
                .padding(.vertical)
                .padding(.bottom, 100)
            }
            .background(Color(hex: "0A0A0A"))
            .navigationTitle("履歴")
            .navigationBarTitleDisplayMode(.large)
        }
    }
    
    var formattedSelectedDate: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "M月d日 (E)"
        formatter.locale = Locale(identifier: "ja_JP")
        return formatter.string(from: selectedDate)
    }
}

struct CalendarGridView: View {
    let daysInMonth: [Date]
    let firstWeekday: Int
    let weekdays = ["日", "月", "火", "水", "木", "金", "土"]
    @Binding var selectedDate: Date
    let workoutStore: WorkoutStore
    
    private let calendar = Calendar.current
    
    var body: some View {
        VStack(spacing: 8) {
            // Weekday Headers
            HStack {
                ForEach(weekdays, id: \.self) { day in
                    Text(day)
                        .font(.caption)
                        .foregroundColor(.gray)
                        .frame(maxWidth: .infinity)
                }
            }
            
            // Days Grid
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7), spacing: 8) {
                // Empty cells for offset
                ForEach(0..<firstWeekday, id: \.self) { _ in
                    Text("")
                        .frame(height: 40)
                }
                
                // Day cells
                ForEach(daysInMonth, id: \.self) { date in
                    let isSelected = calendar.isDate(date, inSameDayAs: selectedDate)
                    let isToday = calendar.isDateInToday(date)
                    let hasWorkout = !workoutStore.workoutsForDate(date).isEmpty
                    
                    Button {
                        selectedDate = date
                    } label: {
                        VStack(spacing: 2) {
                            Text("\(calendar.component(.day, from: date))")
                                .font(.subheadline)
                                .fontWeight(isToday ? .bold : .regular)
                            
                            Circle()
                                .fill(hasWorkout ? Color(hex: "C4FF00") : Color.clear)
                                .frame(width: 5, height: 5)
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 40)
                        .background(
                            RoundedRectangle(cornerRadius: 10)
                                .fill(isSelected ? Color(hex: "FF6B35") : (isToday ? Color(hex: "2A2A2A") : Color.clear))
                        )
                        .foregroundColor(isSelected ? .white : (isToday ? Color(hex: "FF6B35") : .white))
                    }
                }
            }
        }
        .padding()
        .background(Color(hex: "1A1A1A"))
        .cornerRadius(16)
        .padding(.horizontal)
    }
}

struct WorkoutDetailCard: View {
    let workout: Workout
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("\(workout.exercises.count)種目")
                        .font(.headline)
                    Text(String(format: "%.0f分", workout.duration / 60))
                        .font(.caption)
                        .foregroundColor(.gray)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text(String(format: "%.0f kg", workout.totalVolume))
                        .font(.headline)
                        .foregroundColor(Color(hex: "C4FF00"))
                    Text("総ボリューム")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
            }
            
            Divider()
                .background(Color(hex: "2A2A2A"))
            
            ForEach(workout.exercises) { exercise in
                HStack {
                    Image(systemName: exercise.category.icon)
                        .foregroundColor(Color(hex: "FF6B35"))
                    
                    Text(exercise.name)
                        .font(.subheadline)
                    
                    Spacer()
                    
                    Text("\(exercise.sets.count)セット")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
            }
        }
        .padding()
        .background(Color(hex: "1A1A1A"))
        .cornerRadius(16)
        .padding(.horizontal)
    }
}

#Preview {
    HistoryView()
        .environmentObject(WorkoutStore())
        .preferredColorScheme(.dark)
}
