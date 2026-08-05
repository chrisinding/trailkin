import SwiftUI

struct OnboardingView: View {
    @Environment(AppStore.self) private var store
    @State private var page = 0
    @State private var companionName = "Sipo"

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(red: 0.09, green: 0.18, blue: 0.16), TrailkinPalette.bark], startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()
            VStack(spacing: 24) {
                Spacer()
                pageContent
                .foregroundStyle(TrailkinPalette.cream)
                .padding(.horizontal, 28)
                Spacer()
                HStack(spacing: 8) {
                    ForEach(0..<5, id: \.self) { index in
                        Image(systemName: index == page ? "diamond.fill" : "diamond")
                            .font(.caption2)
                            .foregroundStyle(TrailkinPalette.gold)
                    }
                }
                Button(page == 4 ? "Open the Den" : "Continue") {
                    if page == 4 { store.completeOnboarding(companionName: companionName) }
                    else { withAnimation(.easeInOut) { page += 1 } }
                }
                .buttonStyle(.borderedProminent)
                .tint(TrailkinPalette.moss)
                .controlSize(.large)
                .accessibilityLabel(page == 4 ? "Finish onboarding and open the den" : "Continue onboarding")
                .padding(.bottom, 32)
            }
        }
    }

    @ViewBuilder
    private var pageContent: some View {
        switch page {
        case 0:
            onboardingPage(symbol: "tree.fill", title: "A Den Beneath the Great Tree", text: "Travel cozy trails with a loyal companion, discover little treasures, and build a living woodland home together.")
        case 1:
            VStack(spacing: 20) {
                SipoPortrait(size: 180)
                Text("Meet Sipo").font(.largeTitle.bold())
                Text(GameContent.sipo.description).multilineTextAlignment(.center)
            }
        case 2:
            VStack(spacing: 18) {
                SipoPortrait(size: 140)
                Text("What should we call your companion?").font(.title2.bold()).multilineTextAlignment(.center)
                TextField("Sipo", text: $companionName)
                    .textFieldStyle(.roundedBorder)
                    #if os(iOS)
                    .textInputAutocapitalization(.words)
                    #endif
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: 300)
                    .accessibilityLabel("Companion name")
                Button("Keep the name Sipo") { companionName = "Sipo" }
            }
        case 3:
            onboardingPage(symbol: "figure.walk.motion", title: "Journeys Become Adventures", text: "Your real-world journeys help Sipo explore new regions, discover treasures, and improve the den.")
        default:
            onboardingPage(symbol: "door.left.hand.open", title: "Enter the Great Tree Den", text: "Snowline Path is ready. Every journey from here will bring a little more life home.")
        }
    }

    private func onboardingPage(symbol: String, title: String, text: String) -> some View {
        VStack(spacing: 22) {
            Image(systemName: symbol).font(.system(size: 82)).foregroundStyle(TrailkinPalette.gold)
            Text(title).font(.largeTitle.bold()).multilineTextAlignment(.center)
            Text(text).font(.title3).multilineTextAlignment(.center).lineSpacing(5)
        }
    }
}

struct SipoPortrait: View {
    let size: CGFloat

    var body: some View {
        ZStack {
            Rectangle().fill(Color(red: 0.28, green: 0.18, blue: 0.12)).frame(width: size * 0.48, height: size * 0.46).offset(y: size * 0.04)
            Rectangle().fill(Color(red: 0.55, green: 0.29, blue: 0.15)).frame(width: size * 0.52, height: size * 0.48).offset(y: -size * 0.05)
            HStack(spacing: size * 0.38) {
                Rectangle().fill(Color(red: 0.35, green: 0.18, blue: 0.11)).frame(width: size * 0.16, height: size * 0.35)
                Rectangle().fill(Color(red: 0.35, green: 0.18, blue: 0.11)).frame(width: size * 0.16, height: size * 0.35)
            }.offset(y: -size * 0.1)
            HStack(spacing: size * 0.16) {
                Rectangle().fill(.black).frame(width: size * 0.045, height: size * 0.055)
                Rectangle().fill(.black).frame(width: size * 0.045, height: size * 0.055)
            }.offset(y: -size * 0.1)
            Rectangle().fill(Color(red: 0.22, green: 0.12, blue: 0.09)).frame(width: size * 0.23, height: size * 0.14).offset(y: size * 0.06)
            Rectangle().fill(Color(red: 0.67, green: 0.12, blue: 0.1)).frame(width: size * 0.58, height: size * 0.08).offset(y: size * 0.25)
            Rectangle().fill(Color(red: 0.34, green: 0.25, blue: 0.13)).frame(width: size * 0.28, height: size * 0.2).offset(x: size * 0.34, y: size * 0.28)
        }
        .frame(width: size, height: size)
        .drawingGroup(opaque: false, colorMode: .nonLinear)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Blocky portrait of Sipo, a brown trail dog with floppy ears and a red neckerchief")
    }
}

struct OnboardingView_Previews: PreviewProvider {
    static var previews: some View {
        OnboardingView()
            .environment(PreviewSupport.store())
            .previewDisplayName("Compact")
    }
}
