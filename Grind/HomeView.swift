import SwiftUI

struct HomeView: View {
    @EnvironmentObject var workoutStore: WorkoutStore
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Header
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("おかえりなさい")
                                .font(.subheadline)
                                .foregroundColor(.gray)
                            Text("トレーニングを始めよう")
                                .font(.title2)
                                .fontWeight(.bold)
                        }
                        Spacer()
                        Circle()
                            .fill(Color(hex: "2A2A2A"))
                            .frame(width: 44, height: 44)
                            .overlay(
                                Image(systemName: "bell.fill")
                                    .foregroundColor(.gray)
                            )
                    }
                    .padding(.horizontal)
                    
                    // Week Calendar
                    WeekCalendarView()
                    
                    // Quick Stats
                    HStack(spacing: 12) {
                        StatCard(title: "連続記録", value: "\(workoutStore.streak)", unit: "日", icon: "flame.fill", color: Color(hex: "FF6B35"))
                        StatCard(title: "今週", value: "\(workoutStore.thisWeekCount)", unit: "回", icon: "calendar", color: Color(hex: "C4FF00"))
                        StatCard(title: "自己ベスト", value: "3", unit: "種目", icon: "trophy.fill", color: Color(hex: "FFD700"))
                    }
                    .padding(.horizontal)
                    
                    // Recent Workouts
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text("最近のワークアウト")
                                .font(.headline)
                            Spacer()
                            Button("すべて見る") {
                                // Navigate to history
                            }
                            .font(.subheadline)
                            .foregroundColor(Color(hex: "FF6B35"))
                        }
                        .padding(.horizontal)
                        
                        if workoutStore.workouts.isEmpty {
                            EmptyWorkoutCard()
                        } else {
                            ForEach(workoutStore.workouts.prefix(3)) { workout in
                                WorkoutCard(workout: workout)
                            }
                        }
                    }
                }
                .padding(.vertical)
                .padding(.bottom, 100)
            }
            .background(Color(hex: "0A0A0A"))
        }
    }
}

struct WeekCalendarView: View {
    @EnvironmentObject var workoutStore: WorkoutStore
    
    private let calendar = Calendar.current
    private let weekDays = ["日", "月", "火", "水", "木", "金", "土"]
    
    var currentWeekDates: [Date] {
        let today = Date()
        let startOfWeek = calendar.date(from: calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: today))!
        return (0..<7).compactMap { calendar.date(byAdding: .day, value: $0, to: startOfWeek) }
    }
    
    var body: some View {
        HStack(spacing: 8) {
            ForEach(Array(currentWeekDates.enumerated()), id: \.offset) { index, date in
                let isToday = calendar.isDateInToday(date)
                let hasWorkout = !workoutStore.workoutsForDate(date).isEmpty
                
                VStack(spacing: 6) {
                    Text(weekDays[index])
                        .font(.caption)
                        .foregroundColor(.gray)
                    
                    ZStack {
                        Circle()
                            .fill(isToday ? Color(hex: "FF6B35") : (hasWorkout ? Color(hex: "2A2A2A") : Color.clear))
                            .frame(width: 36, height: 36)
                        
                        Text("\(calendar.component(.day, from: date))")
                            .font(.subheadline)
                            .fontWeight(isToday ? .bold : .regular)
                            .foregroundColor(isToday ? .white : (hasWorkout ? Color(hex: "C4FF00") : .white))
                    }
                    
                    Circle()
                        .fill(hasWorkout ? Color(hex: "C4FF00") : Color.clear)
                        .frame(width: 6, height: 6)
                }
            }
        }
        .padding()
        .background(Color(hex: "1A1A1A"))
        .cornerRadius(16)
        .padding(.horizontal)
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let unit: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: icon)
                .foregroundColor(color)
                .font(.title3)
            
            HStack(alignment: .lastTextBaseline, spacing: 2) {
                Text(value)
                    .font(.title)
                    .fontWeight(.bold)
                Text(unit)
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            
            Text(title)
                .font(.caption)
                .foregroundColor(.gray)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(hex: "1A1A1A"))
        .cornerRadius(16)
    }
}

struct WorkoutCard: View {
    let workout: Workout
    
    var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "M/d (E)"
        formatter.locale = Locale(identifier: "ja_JP")
        return formatter.string(from: workout.date)
    }
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(formattedDate)
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                Text("\(workout.exercises.count)種目 \(workout.totalSets)セット")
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
            
            Image(systemName: "chevron.right")
                .foregroundColor(.gray)
                .padding(.leading, 8)
        }
        .padding()
        .background(Color(hex: "1A1A1A"))
        .cornerRadius(16)
        .padding(.horizontal)
    }
}

struct EmptyWorkoutCard: View {
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "dumbbell")
                .font(.largeTitle)
                .foregroundColor(.gray)
            
            Text("まだワークアウトがありません")
                .font(.subheadline)
                .foregroundColor(.gray)
            
            Text("記録タブから最初のトレーニングを始めましょう")
                .font(.caption)
                .foregroundColor(.gray.opacity(0.7))
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 40)
        .background(Color(hex: "1A1A1A"))
        .cornerRadius(16)
        .padding(.horizontal)
    }
}

#Preview {
    HomeView()
        .environmentObject(WorkoutStore())
        .preferredColorScheme(.dark)
}
