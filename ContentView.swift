import SwiftUI
import UserNotifications

// ===== 1. موديل الاشعار =====
struct GlassNotification: Identifiable {
    let id = UUID()
    let appName: String
    let appIcon: String // اسم ايقونة SF Symbol
    let appColor: Color
    let title: String
    let body: String
    let time: String
}

// ===== 2. الشاشة الرئيسية =====
struct ContentView: View {
    @State private var notifications: [GlassNotification] = [
        GlassNotification(appName: "AyuGram", appIcon: "paperplane.fill", appColor: .purple, title: "Ahmed", body: "يعم فين الشكل الشفاف؟ 😂", time: "الآن"),
        GlassNotification(appName: "WhatsApp", appIcon: "message.fill", appColor: .green, title: "ماما", body: "كلت ولا لسه؟", time: "منذ 2د"),
        GlassNotification(appName: "Instagram", appIcon: "camera.fill", appColor: .pink, title: "Instagram", body: "صاحبك نزل ستوري جديد", time: "منذ 5د"),
        GlassNotification(appName: "Telegram", appIcon: "paperplane", appColor: .blue, title: "قناة العروض", body: "خصم 50% النهارده بس 🔥", time: "منذ 10د"),
    ]
    
    @State private var isGlassOn = true
    @State private var blurAmount: Double = 25

    var body: some View {
        ZStack {
            // ===== الخلفية - لازم تكون ملونة عشان الشفافية تبان =====
            LinearGradient(
                colors: [.purple, .blue, .pink],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // ===== الهيدر =====
                HStack {
                    Text("الاشعارات")
                        .font(.system(size: 34, weight: .bold))
                        .foregroundColor(.white)
                    Spacer()
                    // زرار تشغيل / قفل الشفافية
                    Button(action: { isGlassOn.toggle() }) {
                        Image(systemName: isGlassOn ? "sparkles" : "sparkles")
                            .padding(10)
                            .background(.ultraThinMaterial, in: Circle())
                    }
                    .foregroundColor(.white)
                }
                .padding()
                
                // ===== سلايدر التحكم في الـ Blur =====
                VStack(alignment: .leading) {
                    Text("قوة الشفافية: \(Int(blurAmount))")
                        .foregroundColor(.white.opacity(0.9))
                        .font(.caption)
                    Slider(value: $blurAmount, in: 5...50)
                        .tint(.white)
                }
                .padding(.horizontal)
                .padding(.bottom, 10)

                // ===== ليست الاشعارات =====
                ScrollView {
                    VStack(spacing: 12) {
                        ForEach(notifications) { notif in
                            GlassNotificationCard(notif: notif, isGlass: isGlassOn)
                                .swipeActions(edge: .trailing) {
                                    Button(role: .destructive) {
                                        delete(notif)
                                    } label: {
                                        Label("مسح", systemImage: "trash")
                                    }
                                }
                        }
                    }
                    .padding()
                }
                
                // ===== زرار مسح الكل - زي ايوجرام =====
                Button("مسح الكل") {
                    withAnimation(.spring()) {
                        notifications.removeAll()
                    }
                }
                .padding()
                .frame(maxWidth: .infinity)
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20))
                .foregroundColor(.white)
                .padding()
            }
        }
        .onAppear {
            requestPermission()
        }
    }
    
    func delete(_ notif: GlassNotification) {
        notifications.removeAll { $0.id == notif.id }
    }
    
    func requestPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { _, _ in }
    }
}

// ===== 3. كارت الاشعار - ده قلب الشكل الشفاف =====
struct GlassNotificationCard: View {
    let notif: GlassNotification
    let isGlass: Bool
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            // ايقونة التطبيق
            ZStack {
                Circle()
                    .fill(notif.appColor)
                    .frame(width: 42, height: 42)
                Image(systemName: notif.appIcon)
                    .foregroundColor(.white)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(notif.appName)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(.white.opacity(0.7))
                    Spacer()
                    Text(notif.time)
                        .font(.system(size: 12))
                        .foregroundColor(.white.opacity(0.6))
                }
                Text(notif.title)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.white)
                Text(notif.body)
                    .font(.system(size: 15))
                    .foregroundColor(.white.opacity(0.9))
                    .lineLimit(2)
            }
        }
        .padding(16)
        // ===== هنا بقى سحر الـ Liquid Glass =====
        .background(
            ZStack {
                if isGlass {
                    // 1. المادة الشفافة بتاعة ابل
                    RoundedRectangle(cornerRadius: 24)
                        .fill(.ultraThinMaterial)
                    // 2. تدرج لمعة الازاز من فوق
                    RoundedRectangle(cornerRadius: 24)
                        .fill(
                            LinearGradient(
                                colors: [.white.opacity(0.35), .white.opacity(0.05)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                } else {
                    RoundedRectangle(cornerRadius: 24)
                        .fill(Color.black.opacity(0.6))
                }
            }
        )
        // 3. الحافة المنورة - دي اللي بتخليها تبان ازاز
        .overlay(
            RoundedRectangle(cornerRadius: 24)
                .stroke(Color.white.opacity(isGlass ? 0.4 : 0.1), lineWidth: 1)
        )
        // 4. الظل
        .shadow(color: .black.opacity(0.25), radius: 15, x: 0, y: 8)
    }
}
