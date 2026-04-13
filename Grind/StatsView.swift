import SwiftUI
import Charts

struct StatsView: View {
    @EnvironmentObject var workoutStore: WorkoutStore
    @State private var selectedPeriod: StatsPeriod = .week
    
    enum StatsPeriod: String, CaseIterable {
        case week = "週"
        case month = "月"
        case year = "年"
    }
    
    var volumeData: [VolumeDataPoint] {
        let calendar = Calendar.current
        let today = Date()
        
        switch selectedPeriod {
        case .week:
            return (0..<7).reversed().map { dayOffset in
                let date = calendar.date(byAdding: .day, value: -dayOffset, to: today)!
                let volume = workoutStore.workoutsForDate(date).reduce(0) { $0 + $1.totalVolume }
                return VolumeDataPoint(date: date, volume: volume)
            }
        case .month:
            return (0..<4).reversed().map { weekOffset in
                let startOfWeek = calendar.date(byAdding: .weekOfYear, value: -weekOffset, to: today)!
                let volume = workoutStore.workouts
                    .filter { calendar.isDate($0.date, equalTo: startOfWeek, toGranularity: .weekOfYear) }
                    .reduce(0) { $0 + $1.totalVolume }
                return VolumeDataPoint(date: startOfWeek, volume: volume)
            }
        case .year:
            return (0..<12).reversed().map { monthOffset in
                let date = calendar.date(byAdding: .month, value: -monthOffset, to: today)!
                let volume = workoutStore.workouts
                    .filter { calendar.isDate($0.date, equalTo: date, toGranularity: .month) }
                    .reduce(0) { $0 + $1.totalVolume }
                return VolumeDataPoint(date: date, volume: volume)
            }
        }
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Period Selector
                    Picker("期間", selection: $selectedPeriod) {
                        ForEach(StatsPeriod.allCases, id: \.self) { period in
                            Text(period.rawValue).tag(period)
                        }
                    }
                    .pickerStyle(.segmented)
                    .padding(.horizontal)
                    
                    // Volume Chart
                    VStack(alignment: .leading, spacing: 12) {
                        Text("ボリューム推移")
                            .font(.headline)
                        
                        Chart(volumeData) { dataPoint in
                            BarMark(
                                x: .value("日付", dataPoint.date, unit: .day),
                                y: .value("ボリューム", dataPoint.volume)
                            )
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [Color(hex: "FF6B35"), Color(hex: "FF6B35").opacity(0.5)],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .cornerRadius(6)
                        }
                        .chartXAxis {
                            AxisMarks(values: .automatic) { _ in
                                AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5, dash: [5]))
                                    .foregroundStyle(Color.gray.opacity(0.3))
                                AxisValueLabel()
                                    .foregroundStyle(.gray)
                            }
                        }
                        .chartYAxis {
                            AxisMarks(position: .leading) { _ in
                                AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5, dash: [5]))
                                    .foregroundStyle(Color.gray.opacity(0.3))
                                AxisValueLabel()
                                    .foregroundStyle(.gray)
                            }
                        }
                        .frame(height: 200)
                    }
                    .padding()
                    .background(Color(hex: "1A1A1A"))
                    .cornerRadius(16)
                    .padding(.horizontal)
                    
                    // Personal Records
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text("自己ベスト更新")
                                .font(.headline)
                            Spacer()
                            Image(systemName: "trophy.fill")
                                .foregroundColor(Color(hex: "FFD700"))
                        }
                        
                        if workoutStore.workouts.isEmpty {
                            Text("まだ記録がありません")
                                .foregroundColor(.gray)
                                .frame(maxWidth: .infinity)
                                .padding()
                        } else {
                            PersonalRecordRow(exercise: "ベンチプレス", record: "80kg x 5回", date: "今日")
                            PersonalRecordRow(exercise: "スクワット", record: "100kg x 8回", date: "3日前")
                            PersonalRecordRow(exercise: "デッドリフト", record: "120kg x 3回", date: "1週間前")
                        }
                    }
                    .padding()
                    .background(Color(hex: "1A1A1A"))
                    .cornerRadius(16)
                    .padding(.horizontal)
                    
                    // Category Distribution
                    VStack(alignment: .leading, spacing: 12) {
                        Text("部位別セッション")
                            .font(.headline)
                        
                        HStack(spacing: 8) {
                            ForEach(ExerciseCategory.allCases, id: \.self) { category in
                                CategoryStatBar(category: category, percentage: Double.random(in: 0.2...1.0))
                            }
                        }
                        .frame(height: 120)
                    }
                    .padding()
                    .background(Color(hex: "1A1A1A"))
                    .cornerRadius(16)
                    .padding(.horizontal)
                }
                .padding(.vertical)
                .padding(.bottom, 100)
            }
            .background(Color(hex: "0A0A0A"))
            .navigationTitle("統計")
            .navigationBarTitleDisplayMode(.large)
        }
    }
}

struct VolumeDataPoint: Identifiable {
    let id = UUID()
    let date: Date
    let volume: Double
}

struct PersonalRecordRow: View {
    let exercise: String
    let record: String
    let date: String
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(exercise)
                    .fontWeight(.medium)
                Text(date)
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            
            Spacer()
            
            Text(record)
                .foregroundColor(Color(hex: "C4FF00"))
                .fontWeight(.semibold)
        }
        .padding(.vertical, 8)
    }
}

struct CategoryStatBar: View {
    let category: ExerciseCategory
    let percentage: Double
    
    var body: some View {
        VStack {
            Spacer()
            
            RoundedRectangle(cornerRadius: 6)
                .fill(categoryColor)
                .frame(height: CGFloat(percentage * 80))
            
            Text(category.rawValue)
                .font(.caption2)
                .foregroundColor(.gray)
        }
        .frame(maxWidth: .infinity)
    }
    
    var categoryColor: Color {
        switch category {
        case .chest: return Color(hex: "FF6B35")
        case .back: return Color(hex: "4A90D9")
        case .shoulder: return Color(hex: "9B59B6")
        case .arm: return Color(hex: "E74C3C")
        case .leg: return Color(hex: "2ECC71")
        case .abs: return Color(hex: "F1C40F")
        }
    }
}

#Preview {
    StatsView()
        .environmentObject(WorkoutStore())
        .preferredColorScheme(.dark)
}
