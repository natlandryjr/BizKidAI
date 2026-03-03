import SwiftUI
import SafariServices

// MARK: - Paywall View
// Shown when a user attempts to access a premium feature.
// Directs them to bizkid.ai/pricing to subscribe on the web.
// Apple-compliant: does not mention pricing or competitor payment methods.

struct PaywallView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var showSafari = false

    let features: [PaywallFeature] = [
        PaywallFeature(icon: "doc.text.fill", title: "AI Business Plan", description: "Full market analysis, revenue model & 12-month roadmap"),
        PaywallFeature(icon: "chart.line.uptrend.xyaxis", title: "Financial Health Score", description: "Real-time runway tracker, burn rate & revenue insights"),
        PaywallFeature(icon: "globe", title: "AI Website Builder", description: "Describe your business — get a live website in seconds"),
        PaywallFeature(icon: "arrow.right.circle.fill", title: "Step-by-Step Guidance", description: "Personalized founder roadmap from idea to first customer"),
        PaywallFeature(icon: "shield.fill", title: "Priority AI Support", description: "Faster responses and dedicated founder assistance"),
    ]

    var body: some View {
        ZStack {
            // Background gradient — Midnight Amber
            LinearGradient(
                colors: [
                    Color(red: 0.07, green: 0.09, blue: 0.18),
                    Color(red: 0.10, green: 0.13, blue: 0.25),
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            // Subtle honeycomb glow
            Circle()
                .fill(Color(red: 1.0, green: 0.75, blue: 0.0).opacity(0.08))
                .frame(width: 400, height: 400)
                .blur(radius: 80)
                .offset(x: 100, y: -150)

            ScrollView {
                VStack(spacing: 0) {

                    // MARK: - Header
                    VStack(spacing: 16) {
                        // Dismiss button
                        HStack {
                            Spacer()
                            Button(action: { dismiss() }) {
                                Image(systemName: "xmark.circle.fill")
                                    .font(.system(size: 28))
                                    .foregroundColor(.white.opacity(0.4))
                            }
                            .padding(.trailing, 20)
                            .padding(.top, 16)
                        }

                        // Bee icon badge
                        ZStack {
                            Circle()
                                .fill(
                                    LinearGradient(
                                        colors: [
                                            Color(red: 1.0, green: 0.75, blue: 0.0),
                                            Color(red: 1.0, green: 0.55, blue: 0.0),
                                        ],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(width: 80, height: 80)
                                .shadow(color: Color(red: 1.0, green: 0.75, blue: 0.0).opacity(0.5), radius: 20)

                            Image(systemName: "star.fill")
                                .font(.system(size: 36))
                                .foregroundColor(.white)
                        }

                        // Headline
                        VStack(spacing: 8) {
                            Text("Unlock Your Full")
                                .font(.system(size: 32, weight: .bold, design: .rounded))
                                .foregroundColor(.white)
                            Text("Founder Toolkit")
                                .font(.system(size: 32, weight: .bold, design: .rounded))
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [
                                            Color(red: 1.0, green: 0.85, blue: 0.3),
                                            Color(red: 1.0, green: 0.55, blue: 0.0),
                                        ],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                        }
                        .multilineTextAlignment(.center)

                        Text("Everything you need to plan, launch, and grow your business — in one place.")
                            .font(.system(size: 16))
                            .foregroundColor(.white.opacity(0.7))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 32)
                    }
                    .padding(.bottom, 32)

                    // MARK: - Feature List
                    VStack(spacing: 12) {
                        ForEach(features) { feature in
                            FeatureRow(feature: feature)
                        }
                    }
                    .padding(.horizontal, 20)

                    // MARK: - Divider
                    Rectangle()
                        .fill(Color.white.opacity(0.1))
                        .frame(height: 1)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 28)

                    // MARK: - CTA
                    VStack(spacing: 16) {
                        // Primary CTA
                        Button(action: { showSafari = true }) {
                            HStack(spacing: 10) {
                                Text("Get Started — It's Free")
                                    .font(.system(size: 18, weight: .bold, design: .rounded))
                                Image(systemName: "arrow.right")
                                    .font(.system(size: 16, weight: .bold))
                            }
                            .foregroundColor(Color(red: 0.07, green: 0.09, blue: 0.18))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 18)
                            .background(
                                LinearGradient(
                                    colors: [
                                        Color(red: 1.0, green: 0.85, blue: 0.3),
                                        Color(red: 1.0, green: 0.55, blue: 0.0),
                                    ],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                            .shadow(color: Color(red: 1.0, green: 0.65, blue: 0.0).opacity(0.4), radius: 12, y: 4)
                        }
                        .padding(.horizontal, 20)

                        // Secondary dismiss
                        Button(action: { dismiss() }) {
                            Text("Maybe Later")
                                .font(.system(size: 15))
                                .foregroundColor(.white.opacity(0.5))
                        }

                        // Legal note — Apple compliance
                        Text("Manage your subscription at bizkid.ai. Cancel anytime.")
                            .font(.system(size: 12))
                            .foregroundColor(.white.opacity(0.35))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 32)
                    }
                    .padding(.bottom, 48)
                }
            }
        }
        .sheet(isPresented: $showSafari) {
            SafariView(url: URL(string: "https://bizkid.ai/pricing")!)
        }
    }
}

// MARK: - Feature Row
struct PaywallFeature: Identifiable {
    let id = UUID()
    let icon: String
    let title: String
    let description: String
}

struct FeatureRow: View {
    let feature: PaywallFeature

    var body: some View {
        HStack(spacing: 16) {
            // Icon badge
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(red: 1.0, green: 0.75, blue: 0.0).opacity(0.15))
                    .frame(width: 48, height: 48)
                Image(systemName: feature.icon)
                    .font(.system(size: 20))
                    .foregroundColor(Color(red: 1.0, green: 0.75, blue: 0.0))
            }

            // Text
            VStack(alignment: .leading, spacing: 3) {
                Text(feature.title)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.white)
                Text(feature.description)
                    .font(.system(size: 13))
                    .foregroundColor(.white.opacity(0.55))
                    .lineLimit(2)
            }

            Spacer()

            // Checkmark
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 20))
                .foregroundColor(Color(red: 1.0, green: 0.75, blue: 0.0))
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.05))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.white.opacity(0.08), lineWidth: 1)
                )
        )
    }
}

// MARK: - Safari View (Apple-compliant external browser)
struct SafariView: UIViewControllerRepresentable {
    let url: URL

    func makeUIViewController(context: Context) -> SFSafariViewController {
        let config = SFSafariViewController.Configuration()
        config.entersReaderIfAvailable = false
        let vc = SFSafariViewController(url: url, configuration: config)
        vc.preferredBarTintColor = UIColor(red: 0.07, green: 0.09, blue: 0.18, alpha: 1)
        vc.preferredControlTintColor = UIColor(red: 1.0, green: 0.75, blue: 0.0, alpha: 1)
        return vc
    }

    func updateUIViewController(_ uiViewController: SFSafariViewController, context: Context) {}
}

// MARK: - Preview
#Preview {
    PaywallView()
}
