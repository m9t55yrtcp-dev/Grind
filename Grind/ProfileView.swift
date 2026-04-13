import SwiftUI

struct ProfileView: View {
    @State private var userName: String = "ユーザー"
    @State private var notificationsEnabled: Bool = true
    @State private var soundEnabled: Bool = true
    @State private var defaultRestTime: Double = 90
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Profile Header
                    VStack(spacing: 16) {
                        ZStack {
                            Circle()
                                .fill(
                                    LinearGradient(
                                        colors: [Color(hex: "FF6B35"), Color(hex: "FF8F5C")],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(width: 100, height: 100)
                            
                            Text(String(userName.prefix(1)))
                                .font(.system(size: 40, weight: .bold))
                                .foregroundColor(.white)
                        }
                        
                        VStack(spacing: 4) {
                            Text(userName)
                                .font(.title2)
                                .fontWeight(.bold)
                            
                            Text("トレーニング歴: 6ヶ月")
                                .font(.subheadline)
                                .foregroundColor(.gray)
                        }
                        
                        // Stats Row
                        HStack(spacing: 40) {
                            ProfileStatItem(value: "48", label: "ワークアウト")
                            ProfileStatItem(value: "12,450", label: "総ボリューム(kg)")
                            ProfileStatItem(value: "7", label: "最長連続")
                        }
                    }
                    .padding()
                    .background(Color(hex: "1A1A1A"))
                    .cornerRadius(20)
                    .padding(.horizontal)
                    
                    // Settings Sections
                    SettingsSection(title: "トレーニング設定") {
                        VStack(spacing: 0) {
                            SettingsRow(icon: "timer", title: "デフォルト休憩時間", color: Color(hex: "FF6B35")) {
                                Text("\(Int(defaultRestTime))秒")
                                    .foregroundColor(.gray)
                            }
                            
                            Divider().background(Color(hex: "2A2A2A"))
                            
                            SettingsRow(icon: "scalemass", title: "重量単位", color: Color(hex: "4A90D9")) {
                                Text("kg")
                                    .foregroundColor(.gray)
                            }
                            
                            Divider().background(Color(hex: "2A2A2A"))
                            
                            SettingsRow(icon: "list.bullet", title: "種目リストを編集", color: Color(hex: "2ECC71")) {
                                Image(systemName: "chevron.right")
                                    .foregroundColor(.gray)
                            }
                        }
                    }
                    
                    SettingsSection(title: "通知") {
                        VStack(spacing: 0) {
                            SettingsToggleRow(
                                icon: "bell.fill",
                                title: "トレーニングリマインダー",
                                color: Color(hex: "FF6B35"),
                                isOn: $notificationsEnabled
                            )
                            
                            Divider().background(Color(hex: "2A2A2A"))
                            
                            SettingsToggleRow(
                                icon: "speaker.wave.2.fill",
                                title: "タイマー音",
                                color: Color(hex: "9B59B6"),
                                isOn: $soundEnabled
                            )
                        }
                    }
                    
                    SettingsSection(title: "その他") {
                        VStack(spacing: 0) {
                            SettingsRow(icon: "square.and.arrow.up", title: "データをエクスポート", color: Color(hex: "4A90D9")) {
                                Image(systemName: "chevron.right")
                                    .foregroundColor(.gray)
                            }
                            
                            Divider().background(Color(hex: "2A2A2A"))
                            
                            SettingsRow(icon: "questionmark.circle", title: "ヘルプ", color: Color(hex: "2ECC71")) {
                                Image(systemName: "chevron.right")
                                    .foregroundColor(.gray)
                            }
                            
                            Divider().background(Color(hex: "2A2A2A"))
                            
                            SettingsRow(icon: "info.circle", title: "バージョン", color: Color.gray) {
                                Text("1.0.0")
                                    .foregroundColor(.gray)
                            }
                        }
                    }
                }
                .padding(.vertical)
                .padding(.bottom, 100)
            }
            .background(Color(hex: "0A0A0A"))
            .navigationTitle("設定")
            .navigationBarTitleDisplayMode(.large)
        }
    }
}

struct ProfileStatItem: View {
    let value: String
    let label: String
    
    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.title3)
                .fontWeight(.bold)
            Text(label)
                .font(.caption)
                .foregroundColor(.gray)
        }
    }
}

struct SettingsSection<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.subheadline)
                .foregroundColor(.gray)
                .padding(.horizontal)
            
            content
                .background(Color(hex: "1A1A1A"))
                .cornerRadius(16)
                .padding(.horizontal)
        }
    }
}

struct SettingsRow<Accessory: View>: View {
    let icon: String
    let title: String
    let color: Color
    @ViewBuilder let accessory: Accessory
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(color)
                .frame(width: 30)
            
            Text(title)
            
            Spacer()
            
            accessory
        }
        .padding()
    }
}

struct SettingsToggleRow: View {
    let icon: String
    let title: String
    let color: Color
    @Binding var isOn: Bool
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(color)
                .frame(width: 30)
            
            Text(title)
            
            Spacer()
            
            Toggle("", isOn: $isOn)
                .tint(Color(hex: "FF6B35"))
        }
        .padding()
    }
}

#Preview {
    ProfileView()
        .preferredColorScheme(.dark)
}
