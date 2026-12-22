import SwiftUI

/// Printed roll illustrations are reused at rail, menu and workbench sizes.
struct RollArtwork: View {
    let kind: String

    private var assetName: String {
        switch kind.lowercased() {
        case "cucumber", "pickle": return "RollCucumber"
        case "avocado": return "RollAvocado"
        case "tuna": return "RollTuna"
        case "shrimp": return "RollShrimp"
        case "crab": return "RollCrab"
        case "mushroom": return "RollMushroom"
        case "tofu": return "RollTofu"
        case "egg": return "RollEgg"
        case "sweetpotato": return "RollSweetpotato"
        default: return "RollSalmon"
        }
    }

    var body: some View {
        Image(assetName)
            .resizable()
            .scaledToFit()
            .clipShape(Circle())
            .accessibilityHidden(true)
    }
}

struct NoriSeal: View {
    let size: CGFloat

    var body: some View {
        Image("CounterSeal")
            .resizable()
            .frame(width: size, height: size)
            .clipShape(RoundedRectangle(cornerRadius: size * CounterRadius.sealRatio, style: .continuous))
            .accessibilityHidden(true)
    }
}

/// The grid lives behind the scroll view. Scrolling never invalidates its drawing.
struct KitchenPaper: View {
    var body: some View {
        ZStack(alignment: .topTrailing) {
            CounterPalette.paper
            RadialGradient(colors: [CounterPalette.halo, CounterPalette.clear],
                           center: .topTrailing, startRadius: 4, endRadius: 460)
            Canvas { context, size in
                var grid = Path()
                for x in stride(from: 0, to: size.width, by: CounterSpace.gridPitch) {
                    grid.move(to: CGPoint(x: x, y: 0))
                    grid.addLine(to: CGPoint(x: x, y: size.height))
                }
                for y in stride(from: 0, to: size.height, by: CounterSpace.gridPitch) {
                    grid.move(to: CGPoint(x: 0, y: y))
                    grid.addLine(to: CGPoint(x: size.width, y: y))
                }
                context.stroke(grid, with: .color(CounterPalette.grid), lineWidth: 0.6)
            }
            .mask(LinearGradient(colors: [CounterPalette.ink, CounterPalette.clear], startPoint: .top, endPoint: .bottom))
            .drawingGroup()
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// Registration marks stay stationary while the food illustration changes.
struct CounterPlatePrint: View {
    let kind: String

    var body: some View {
        ZStack {
            Canvas { context, size in
                let diameter = min(size.width, size.height) * 0.97
                context.translateBy(x: size.width / 2, y: size.height / 2)
                for scale in [0.78, 0.95, 1.0] {
                    let r = diameter * scale / 2
                    let ring = Path(ellipseIn: CGRect(x: -r, y: -r, width: 2 * r, height: 2 * r))
                    context.stroke(ring, with: .color(CounterPalette.muted.opacity(0.25)), lineWidth: 0.7)
                }
                for tick in 0..<48 {
                    var path = Path()
                    path.move(to: CGPoint(x: 0, y: -diameter * 0.49))
                    path.addLine(to: CGPoint(x: 0, y: -diameter * (tick.isMultiple(of: 4) ? 0.445 : 0.47)))
                    context.stroke(path, with: .color(CounterPalette.bright.opacity(0.56)), lineWidth: 0.9)
                    context.rotate(by: .degrees(7.5))
                }
            }
            .drawingGroup()
            if kind == "salmon" {
                Image("SalmonPlate").resizable().scaledToFit().padding(CounterSpace.s11)
            } else {
                RollArtwork(kind: kind).padding(CounterSpace.s17)
            }
        }
        .accessibilityHidden(true)
    }
}

struct CounterRule: View {
    var dashed = false

    var body: some View {
        GeometryReader { proxy in
            Path { p in
                p.move(to: .zero)
                p.addLine(to: CGPoint(x: proxy.size.width, y: 0))
            }.stroke(CounterPalette.line, style: StrokeStyle(lineWidth: 1, dash: dashed ? [3, 4] : []))
        }
        .frame(height: 1)
        .accessibilityHidden(true)
    }
}
