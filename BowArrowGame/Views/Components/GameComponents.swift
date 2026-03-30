import SwiftUI

struct GameBackgroundView: View {
    var body: some View {
        GeometryReader { proxy in
            let w = proxy.size.width
            let h = proxy.size.height
            Image("backgroundPhoto")
                .resizable()
                .scaledToFill()
                .frame(width: w * 1.18, height: h * 1.18)
                .position(x: w / 2, y: h / 2 + 50)
                .clipped()
                .ignoresSafeArea()
                .accessibilityHidden(true)
        }
    }
}

struct StartBackgroundView: View {
    var body: some View {
        GeometryReader { proxy in
            let w = proxy.size.width
            let h = proxy.size.height
            Image("startBackground")
                .resizable()
                .scaledToFill()
                .frame(width: w * 1.08, height: h * 1.08)
                .position(x: w / 2, y: h / 2)
                .clipped()
                .ignoresSafeArea()
                .overlay(Color.black.opacity(0.45))
                .accessibilityHidden(true)
        }
    }
}

struct AvatarPicker: View {
    let titleKey: String
    let highlightLabelKey: String
    @Binding var selection: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(titleKey)
                .font(.headline)
                .foregroundStyle(.white)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(avatarOptions) { option in
                        Button(action: { selection = option.id }) {
                            ZStack(alignment: .topTrailing) {
                                Image(option.imageName)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 64, height: 64)
                                    .clipShape(Circle())
                                    .overlay(
                                        Circle()
                                            .stroke(selection == option.id ? Color.yellow : Color.white.opacity(0.3), lineWidth: 3)
                                    )

                                if selection == option.id {
                                    Text(highlightLabelKey)
                                        .font(.caption2.bold())
                                        .padding(.horizontal, 6)
                                        .padding(.vertical, 2)
                                        .background(Color.yellow)
                                        .foregroundStyle(.black)
                                        .clipShape(Capsule())
                                        .offset(x: 6, y: -6)
                                }
                            }
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(Text(option.nameKey))
                        .accessibilityAddTraits(selection == option.id ? .isSelected : [])
                    }
                }
                .padding(.vertical, 4)
            }
        }
    }
}

struct StatPill: View {
    let label: String
    let value: Int

    var body: some View {
        HStack(spacing: 6) {
            Text("\(label):")
            Text("\(value)")
                .font(.subheadline.monospacedDigit())
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(.white.opacity(0.15))
        .clipShape(Capsule())
        .accessibilityLabel(Text(String(format: NSLocalizedString("stat_format", comment: ""), label, value)))
    }
}

struct AimLine: View {
    let start: CGPoint
    let end: CGPoint

    var body: some View {
        Path { path in
            path.move(to: start)
            path.addLine(to: end)
        }
        .stroke(style: StrokeStyle(lineWidth: 3, lineCap: .round, dash: [6, 6]))
        .foregroundStyle(.yellow)
        .accessibilityHidden(true)
    }
}

struct TargetView: View {
    let radius: CGFloat

    var body: some View {
        ZStack {
            Circle().fill(.red)
            Circle().fill(.white).padding(radius * 0.25)
            Circle().fill(.red).padding(radius * 0.5)
        }
        .frame(width: radius * 2, height: radius * 2)
        .shadow(radius: 4)
        .accessibilityHidden(true)
    }
}

struct ArrowView: View {
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 3)
                .fill(Color(red: 0.92, green: 0.87, blue: 0.78))
                .frame(height: 4)
            Rectangle()
                .fill(Color(red: 0.55, green: 0.35, blue: 0.2))
                .frame(height: 2)
                .offset(y: -3)
            ArrowHead()
                .fill(Color(red: 0.8, green: 0.8, blue: 0.9))
                .frame(width: 5, height: 6)
                .offset(x: 18)
            Fletching()
                .fill(Color(red: 0.9, green: 0.2, blue: 0.2))
                .frame(width: 5, height: 6)
                .offset(x: -18)
        }
        .shadow(radius: 2)
        .accessibilityHidden(true)
    }
}

struct BowView: View {
    var body: some View {
        ZStack {
            BowCurve()
                .stroke(Color(red: 0.72, green: 0.45, blue: 0.2), lineWidth: 6)
            Path { path in
                path.move(to: CGPoint(x: 8, y: 8))
                path.addLine(to: CGPoint(x: 8, y: 132))
            }
            .stroke(.white.opacity(0.7), lineWidth: 2)
        }
        .shadow(radius: 3)
        .accessibilityHidden(true)
    }
}

struct BowCurve: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.minY + 4))
        path.addCurve(to: CGPoint(x: rect.midX, y: rect.maxY - 4),
                      control1: CGPoint(x: rect.minX - 8, y: rect.minY + 18),
                      control2: CGPoint(x: rect.minX - 8, y: rect.maxY - 18))
        return path
    }
}

struct HitBurstView: View {
    @State private var scale: CGFloat = 0.2
    @State private var opacity: Double = 1.0

    var body: some View {
        ZStack {
            Circle()
                .stroke(Color.yellow.opacity(0.9), lineWidth: 3)
                .frame(width: 24, height: 24)
            Circle()
                .fill(Color.orange.opacity(0.6))
                .frame(width: 10, height: 10)
        }
        .scaleEffect(scale)
        .opacity(opacity)
        .onAppear {
            withAnimation(.easeOut(duration: 0.35)) {
                scale = 1.6
                opacity = 0
            }
        }
        .accessibilityHidden(true)
    }
}

struct ArrowHead: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

struct Fletching: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.midY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}
