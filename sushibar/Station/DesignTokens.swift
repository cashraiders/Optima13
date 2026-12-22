import SwiftUI

/// The station, UIKit instruments and native controls share this sRGB ink set.
enum CounterPalette {
    static let paper = pigment(0x131A24)
    static let surface = pigment(0x182230)
    static let raised = pigment(0x202F40)
    static let ink = pigment(0xF9FAFC)
    static let muted = pigment(0xB6C2D2)
    static let line = pigment(0x364459)
    static let orange = pigment(0xFF6B2B)
    static let bright = pigment(0xFFAB64)
    static let teal = pigment(0x80DFCC)
    static let herb = pigment(0x1B373D)
    static let paleOrange = pigment(0x402D27)
    static let plate = pigment(0x25364A)
    static let destructive = pigment(0xFF8A82)
    static let shadow = pigment(0x050A12).opacity(0.39)
    static let clear = Color.clear
    static let grid = pigment(0x98B8DD).opacity(0.08)
    static let halo = pigment(0x335575).opacity(0.32)

    private static func pigment(_ value: UInt32) -> Color {
        Color(.sRGB, red: Double((value >> 16) & 255) / 255,
              green: Double((value >> 8) & 255) / 255, blue: Double(value & 255) / 255)
    }
}

/// Point scale shared by SwiftUI stacks and UIKit insets.
enum CounterSpace {
    static let s0: CGFloat = 0
    static let s2: CGFloat = 2
    static let s3: CGFloat = 3
    static let s4: CGFloat = 4
    static let s5: CGFloat = 5
    static let s6: CGFloat = 6
    static let s7: CGFloat = 7
    static let s8: CGFloat = 8
    static let s9: CGFloat = 9
    static let s10: CGFloat = 10
    static let s11: CGFloat = 11
    static let s12: CGFloat = 12
    static let s13: CGFloat = 13
    static let s14: CGFloat = 14
    static let s15: CGFloat = 15
    static let s16: CGFloat = 16
    static let s17: CGFloat = 17
    static let s18: CGFloat = 18
    static let s20: CGFloat = 20
    static let s21: CGFloat = 21
    static let s22: CGFloat = 22
    static let s23: CGFloat = 23
    static let s24: CGFloat = 24
    static let s28: CGFloat = 28
    static let gridPitch: CGFloat = 24
}

enum CounterRadius {
    static let r1: CGFloat = 1
    static let r2: CGFloat = 2
    static let matSlat: CGFloat = 2.5
    static let r3: CGFloat = 3
    static let r4: CGFloat = 4
    static let r7: CGFloat = 7
    static let platedRoll: CGFloat = 0.37
    static let platedRice: CGFloat = 0.88
    static let platedCore: CGFloat = 0.3
    static let r6: CGFloat = 6
    static let r9: CGFloat = 9
    static let r10: CGFloat = 10
    static let r12: CGFloat = 12
    static let r14: CGFloat = 14
    static let r15: CGFloat = 15
    static let r16: CGFloat = 16
    static let r18: CGFloat = 18
    static let r20: CGFloat = 20
    static let sealRatio: CGFloat = 0.25
}

enum CounterMeasure {
    static let margin = CounterSpace.s20
    static let radius = CounterRadius.r18
    static let shadowRadius: CGFloat = 12
    static let shadowDrop: CGFloat = 6
}

extension Font {
    static func counterLabel(_ size: CGFloat = 10) -> Font {
        .system(size: size, weight: .semibold, design: .monospaced)
    }
}

extension View {
    func floatingTicketShadow() -> some View {
        shadow(color: CounterPalette.shadow, radius: CounterMeasure.shadowRadius,
               x: CounterSpace.s0, y: CounterMeasure.shadowDrop)
    }
}
