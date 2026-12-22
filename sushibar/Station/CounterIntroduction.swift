import SwiftUI

/// Rice grains sweep around a nori ring in assembly order. The animation
/// exists only during launch and becomes a static seal with Reduce Motion.
struct CounterOpeningScreen: View {
    @Environment(\.accessibilityReduceMotion) private var quiet
    @State private var opening = Date.now

    var body: some View {
        ZStack {
            KitchenPaper()
            VStack(spacing: CounterSpace.s21) {
                TimelineView(.animation(minimumInterval: 1.0 / 30.0, paused: quiet)) { frame in
                    let phase = quiet ? 1 : min(1, max(0, frame.date.timeIntervalSince(opening) / 0.95))
                    Canvas { context, size in
                        context.translateBy(x: size.width / 2, y: size.height / 2)
                        for grain in 0..<36 {
                            let progress = min(1, max(0, (phase * 43 - Double(grain)) / 7))
                            let distance = 64 + (1 - progress) * 17
                            let bounds = CGRect(x: -2.0, y: -distance, width: 4, height: 9)
                            let rice = Path(ellipseIn: bounds)
                            context.fill(rice, with: .color(CounterPalette.muted.opacity(0.18)))
                            context.fill(rice, with: .color((grain.isMultiple(of: 3) ? CounterPalette.orange : CounterPalette.ink).opacity(progress)))
                            context.rotate(by: .degrees(10))
                        }
                    }
                    .overlay { NoriSeal(size: 83).rotationEffect(.degrees((phase - 1) * 25)) }
                }
                .frame(width: 174, height: 174)
                Text("Nori Counter").font(.system(size: 38, weight: .bold)).tracking(-1.6)
                Text("OPENING THE STATION").font(.counterLabel()).tracking(2.2)
                    .foregroundStyle(CounterPalette.orange)
            }
            .foregroundStyle(CounterPalette.ink)
        }
        .accessibilityElement(children: .combine)
    }
}

struct CounterIntroductionScreen: View {
    let finish: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: CounterSpace.s0) {
                HStack(spacing: CounterSpace.s9) {
                    NoriSeal(size: 33)
                    Text("Nori Counter").font(.title3.bold()).tracking(-0.7)
                    Spacer()
                    Text("FIRST SHIFT").font(.counterLabel()).tracking(1).foregroundStyle(CounterPalette.orange)
                }
                CounterRule().padding(.vertical, CounterSpace.s16)
                HStack {
                    VStack(alignment: .leading, spacing: CounterSpace.s8) {
                        Text("AT THE COUNTER").font(.counterLabel()).tracking(1.0)
                        Text("From rail\nto plate.")
                            .font(.system(size: 37, weight: .bold))
                            .tracking(-1.8).fixedSize(horizontal: false, vertical: true)
                    }
                    .foregroundStyle(CounterPalette.ink)
                    Spacer(minLength: CounterSpace.s0)
                    CounterPlatePrint(kind: "salmon").aspectRatio(1, contentMode: .fit)
                        .frame(maxWidth: 148).accessibilityHidden(true)
                        .mask(RoundedRectangle(cornerRadius: CounterRadius.r16))
                }
                .padding(CounterSpace.s16).frame(maxWidth: .infinity, minHeight: 145)
                .background(CounterPalette.plate, in: RoundedRectangle(cornerRadius: CounterRadius.r15))
                Text("Three sample tickets and a stocked pantry are ready for your first shift.")
                    .font(.body).foregroundStyle(CounterPalette.muted)
                    .padding(.top, CounterSpace.s20).padding(.bottom, CounterSpace.s10)
                guideRow("ticket", title: "Pick up a ticket", detail: "Open the lead order to see its ingredients and batch size.")
                CounterRule()
                guideRow("square.split.2x1", title: "Slice, roll, plate", detail: "Swipe through the fillings, pull the mat and tap to plate each piece. Starting prep uses stock.")
                CounterRule()
                guideRow("storefront", title: "Set up your counter", detail: "Set up a location in Settings. Use Pantry to check dates and Menu to write new rolls.")
            }
            .frame(maxWidth: 610).padding(.horizontal, CounterSpace.s22).padding(.top, CounterSpace.s12)
            .frame(maxWidth: .infinity)
        }
        .safeAreaInset(edge: .bottom, spacing: CounterSpace.s0) {
            Button(action: finish) {
                HStack { Text("Open station"); Spacer(); Image(systemName: "arrow.right") }
                    .font(.headline).padding(.horizontal, CounterSpace.s18).frame(height: 52)
                    .foregroundStyle(CounterPalette.surface)
                    .background(CounterPalette.orange, in: RoundedRectangle(cornerRadius: CounterRadius.r12))
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("introduction.open")
            .padding(.horizontal, CounterSpace.s22).padding(.vertical, CounterSpace.s10)
            .background(CounterPalette.paper)
        }
        .background { KitchenPaper() }
        .foregroundStyle(CounterPalette.ink)
    }

    private func guideRow(_ symbol: String, title: String, detail: String) -> some View {
        HStack(alignment: .top, spacing: CounterSpace.s13) {
            Image(systemName: symbol).font(.system(size: 17, weight: .medium))
                .frame(width: 35, height: 35)
                .background(CounterPalette.herb, in: RoundedRectangle(cornerRadius: CounterRadius.r9))
                .foregroundStyle(CounterPalette.teal)
            VStack(alignment: .leading, spacing: CounterSpace.s3) {
                Text(title).font(.headline)
                Text(detail).font(.subheadline).foregroundStyle(CounterPalette.muted)
            }
        }
        .padding(.vertical, CounterSpace.s13)
    }
}
