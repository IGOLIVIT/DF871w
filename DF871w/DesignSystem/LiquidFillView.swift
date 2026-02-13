//
//  LiquidFillView.swift
//  DF871w
//
//  Smooth liquid fill animation for hydration progress.
//  Respects Reduce Motion with static fallback.
//

import SwiftUI

enum VisualStyle: String, CaseIterable, Codable {
    case glass = "Glass"
    case softWave = "Soft Wave"
    case minimalRing = "Minimal Ring"
}

struct LiquidFillView: View {
    let progress: Double // 0...1
    let style: VisualStyle
    
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    
    private var displayProgress: Double {
        min(1, max(0, progress))
    }
    
    var body: some View {
        Group {
            if reduceMotion {
                StaticFillView(progress: displayProgress, style: style)
            } else {
                AnimatedFillView(progress: displayProgress, style: style)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Hydration progress")
        .accessibilityValue("\(Int(displayProgress * 100)) percent")
    }
}

// MARK: - Static (Reduce Motion Fallback)

private struct StaticFillView: View {
    let progress: Double
    let style: VisualStyle
    
    var body: some View {
        Group {
            if style == .minimalRing {
                RingProgressView(progress: progress, lineWidth: 12)
            } else {
                GeometryReader { geo in
                    ZStack(alignment: .bottom) {
                        styleBackground(in: geo.size)
                        Rectangle()
                            .fill(Theme.waterAccent.gradient)
                            .frame(height: geo.size.height * progress)
                    }
                    .clipShape(containerShape())
                }
            }
        }
    }
    
    @ViewBuilder
    private func styleBackground(in size: CGSize) -> some View {
        switch style {
        case .glass:
            RoundedRectangle(cornerRadius: Radius.lg)
                .fill(Theme.cardSurface.opacity(0.6))
                .overlay(
                    RoundedRectangle(cornerRadius: Radius.lg)
                        .stroke(Theme.divider.opacity(0.5), lineWidth: 1)
                )
        case .softWave, .minimalRing:
            Circle()
                .fill(Theme.secondaryBackground)
        }
    }
    
    private func containerShape() -> AnyShape {
        switch style {
        case .glass:
            AnyShape(RoundedRectangle(cornerRadius: Radius.lg))
        case .softWave, .minimalRing:
            AnyShape(Circle())
        }
    }
}

// MARK: - Animated Fill

private struct AnimatedFillView: View {
    let progress: Double
    let style: VisualStyle
    
    @State private var wavePhase: CGFloat = 0
    
    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .bottom) {
                // Background
                styleBackground(in: geo.size)
                
                // Animated fill
                fillContent(in: geo)
            }
            .clipShape(containerShape())
        }
        .onAppear {
            withAnimation(.linear(duration: 3).repeatForever(autoreverses: false)) {
                wavePhase = .pi * 2
            }
        }
    }
    
    @ViewBuilder
    private func fillContent(in geo: GeometryProxy) -> some View {
        let fillHeight = geo.size.height * progress
        
        switch style {
        case .glass:
            glassFill(height: fillHeight, width: geo.size.width)
        case .softWave:
            waveFill(height: fillHeight, width: geo.size.width, size: geo.size)
        case .minimalRing:
            ringFill(in: geo)
        }
    }
    
    private func glassFill(height: CGFloat, width: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: Radius.lg)
            .fill(Theme.waterAccent.gradient)
            .frame(height: height)
    }
    
    private func waveFill(height: CGFloat, width: CGFloat, size: CGSize) -> some View {
        WaveFillShape(phase: wavePhase, amplitude: 6)
            .fill(Theme.waterAccent.gradient)
            .frame(height: max(1, height))
    }
    
    private func ringFill(in geo: GeometryProxy) -> some View {
        RingProgressView(progress: progress, lineWidth: 12)
            .frame(width: min(geo.size.width, geo.size.height), height: min(geo.size.width, geo.size.height))
            .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    @ViewBuilder
    private func styleBackground(in size: CGSize) -> some View {
        switch style {
        case .glass:
            RoundedRectangle(cornerRadius: Radius.lg)
                .fill(Theme.cardSurface.opacity(0.6))
                .overlay(
                    RoundedRectangle(cornerRadius: Radius.lg)
                        .stroke(Theme.divider.opacity(0.5), lineWidth: 1)
                )
        case .softWave, .minimalRing:
            Circle()
                .fill(Theme.secondaryBackground)
        }
    }
    
    private func containerShape() -> AnyShape {
        switch style {
        case .glass:
            AnyShape(RoundedRectangle(cornerRadius: Radius.lg))
        case .softWave, .minimalRing:
            AnyShape(Circle())
        }
    }
}

// MARK: - Wave Fill Shape (bottom-up liquid with wave at top)

private struct WaveFillShape: Shape {
    var phase: CGFloat
    var amplitude: CGFloat
    
    var animatableData: CGFloat {
        get { phase }
        set { phase = newValue }
    }
    
    func path(in rect: CGRect) -> Path {
        guard rect.height > 0 else { return Path() }
        var path = Path()
        path.move(to: CGPoint(x: 0, y: rect.height))
        path.addLine(to: CGPoint(x: 0, y: amplitude + 4))
        
        for x in stride(from: 0, through: rect.width + 24, by: 3) {
            let relativeX = x / max(1, rect.width)
            let sine = sin(relativeX * .pi * 2 + phase)
            let y = amplitude * sine + amplitude + 4
            path.addLine(to: CGPoint(x: x, y: y))
        }
        
        path.addLine(to: CGPoint(x: rect.width + 24, y: rect.height))
        path.closeSubpath()
        return path
    }
}

// MARK: - Ring Progress (for Minimal Ring style alternative)

struct RingProgressView: View {
    let progress: Double
    let lineWidth: CGFloat
    
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    
    var body: some View {
        ZStack {
            Circle()
                .stroke(Theme.divider.opacity(0.3), lineWidth: lineWidth)
            
            Circle()
                .trim(from: 0, to: min(1, max(0, progress)))
                .stroke(
                    Theme.waterAccent.gradient,
                    style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .animation(reduceMotion ? nil : .easeInOut(duration: 0.5), value: progress)
        }
    }
}

#Preview("Liquid Fill") {
    VStack(spacing: 24) {
        LiquidFillView(progress: 0.48, style: .glass)
            .frame(width: 120, height: 200)
        
        LiquidFillView(progress: 0.75, style: .softWave)
            .frame(width: 160, height: 160)
    }
    .padding()
}
