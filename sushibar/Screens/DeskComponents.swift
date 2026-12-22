import SwiftUI

struct DeskPage<Content: View>: View {
    @ViewBuilder let content: () -> Content

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: CounterSpace.s23, content: content)
                .frame(maxWidth: 660, alignment: .leading)
                .padding(.horizontal, CounterSpace.s22)
                .padding(.top, CounterSpace.s12)
                .padding(.bottom, CounterSpace.s28)
                .frame(maxWidth: .infinity)
        }
        .scrollDismissesKeyboard(.interactively)
        .background { KitchenPaper() }
        .foregroundStyle(CounterPalette.ink)
    }
}

struct DeskHeading: View {
    var eyebrow: String
    var title: String
    var detail: String? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: CounterSpace.s8) {
            DeskCaption(text: eyebrow, color: CounterPalette.orange)
            Text(title)
                .font(.system(.largeTitle, design: .default, weight: .bold))
                .tracking(-1.6)
                .foregroundStyle(CounterPalette.ink)
                .fixedSize(horizontal: false, vertical: true)
            if let detail {
                Text(detail)
                    .font(.subheadline)
                    .foregroundStyle(CounterPalette.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct DeskCaption: View {
    var text: String
    var color: Color = CounterPalette.muted
    var body: some View {
        Text(text.uppercased())
            .font(.system(.caption2, design: .monospaced, weight: .semibold))
            .tracking(1.05)
            .foregroundStyle(color)
    }
}

struct DeskSectionLine: View {
    var title: String
    var detail: String? = nil

    var body: some View {
        HStack(spacing: CounterSpace.s10) {
            DeskCaption(text: title).layoutPriority(1)
            Rectangle().fill(CounterPalette.line).frame(height: 1)
            if let detail { DeskCaption(text: detail) }
        }
        .accessibilityAddTraits(.isHeader)
    }
}

struct DeskPrimaryLabel: View {
    var title: String
    var symbol: String
    @Environment(\.isEnabled) private var enabled

    var body: some View {
        HStack(spacing: CounterSpace.s12) {
            Text(title)
            Spacer(minLength: CounterSpace.s4)
            Image(systemName: symbol)
                .accessibilityHidden(true)
        }
        .font(.headline)
        .padding(.horizontal, CounterSpace.s18)
        .frame(minHeight: 52)
        .background(enabled ? CounterPalette.orange : CounterPalette.muted, in: RoundedRectangle(cornerRadius: CounterRadius.r12))
        .foregroundStyle(CounterPalette.paper)
        .contentShape(Rectangle())
    }
}

struct DeskTextButton: View {
    var title: String
    var symbol: String

    var body: some View {
        HStack(spacing: CounterSpace.s5) {
            Image(systemName: symbol).accessibilityHidden(true)
            Text(title)
        }
        .font(.subheadline.weight(.semibold))
        .foregroundStyle(CounterPalette.orange)
        .padding(.vertical, CounterSpace.s8)
    }
}

struct DeskPanel<Content: View>: View {
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: CounterSpace.s13, content: content)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(CounterSpace.s16)
            .background(CounterPalette.surface, in: RoundedRectangle(cornerRadius: CounterRadius.r15))
            .overlay {
                RoundedRectangle(cornerRadius: CounterRadius.r15)
                    .strokeBorder(CounterPalette.line, lineWidth: 1)
            }
    }
}

struct DeskEmptyState: View {
    var symbol: String
    var title: String
    var detail: String

    var body: some View {
        DeskPanel {
            Image(systemName: symbol)
                .font(.title2.weight(.medium))
                .foregroundStyle(CounterPalette.orange)
                .accessibilityHidden(true)
            Text(title).font(.headline)
            Text(detail).font(.subheadline).foregroundStyle(CounterPalette.muted)
        }
    }
}

struct DeskMessage: View {
    var text: String
    var body: some View {
        Label(text, systemImage: "exclamationmark.circle")
            .font(.subheadline)
            .foregroundStyle(CounterPalette.orange)
            .accessibilityLabel("Attention. " + text)
    }
}

struct DeskSearch: View {
    var prompt: String
    @Binding var text: String
    var body: some View {
        HStack(spacing: CounterSpace.s10) {
            Image(systemName: "magnifyingglass").foregroundStyle(CounterPalette.muted)
            TextField(prompt, text: $text, prompt: Text(prompt).foregroundStyle(CounterPalette.muted))
                .font(.subheadline)
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)
            if !text.isEmpty {
                Button {
                    text = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(CounterPalette.muted)
                        .padding(CounterSpace.s8)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Clear search")
            }
        }
        .padding(.leading, CounterSpace.s14)
        .padding(.trailing, CounterSpace.s8)
        .frame(minHeight: 48)
        .background(CounterPalette.surface, in: RoundedRectangle(cornerRadius: CounterRadius.r12))
        .overlay {
            RoundedRectangle(cornerRadius: CounterRadius.r12).strokeBorder(CounterPalette.line)
        }
    }
}

struct DeskLinkRow: View {
    var symbol: String
    var title: String
    var detail: String? = nil
    var accessory = "chevron.right"

    var body: some View {
        HStack(spacing: CounterSpace.s13) {
            Image(systemName: symbol)
                .font(.system(size: 16, weight: .medium))
                .frame(width: 35, height: 35)
                .background(CounterPalette.paleOrange, in: RoundedRectangle(cornerRadius: CounterRadius.r9))
                .foregroundStyle(CounterPalette.orange)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: CounterSpace.s3) {
                Text(title).font(.body.weight(.medium)).foregroundStyle(CounterPalette.ink)
                if let detail {
                    Text(detail).font(.caption).foregroundStyle(CounterPalette.muted)
                }
            }
            Spacer()
            Image(systemName: accessory)
                .font(.caption.weight(.bold)).foregroundStyle(CounterPalette.muted)
                .accessibilityHidden(true)
        }
        .padding(.vertical, CounterSpace.s4)
        .frame(minHeight: 44)
        .contentShape(Rectangle())
    }
}

struct DeskRule: View {
    var body: some View {
        Rectangle().fill(CounterPalette.line).frame(height: 1).accessibilityHidden(true)
    }
}
