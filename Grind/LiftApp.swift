import SwiftUI

@main
struct LiftApp: App {
    @StateObject private var workoutStore = WorkoutStore()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(workoutStore)
                .preferredColorScheme(.dark)
        }
    }
}
