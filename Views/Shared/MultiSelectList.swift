import SwiftUI

/// A list of options with checkmarks, for picking several (occasions, colours).
/// Selected labels are kept in the order of `options`.
@available(iOS 26.0, *)
struct MultiSelectList: View {
    struct Option: Identifiable {
        let label: String
        var swatch: Color? = nil
        var id: String { label }
    }

    let title: String
    let options: [Option]
    @Binding var selection: [String]

    var body: some View {
        List(options) { option in
            Button {
                toggle(option.label)
            } label: {
                HStack(spacing: 12) {
                    if let swatch = option.swatch {
                        Circle()
                            .fill(swatch)
                            .overlay(Circle().strokeBorder(.secondary.opacity(0.4), lineWidth: 1))
                            .frame(width: 22, height: 22)
                            .accessibilityHidden(true)
                    }
                    Text(option.label)
                        .foregroundStyle(Theme.ink)
                    Spacer()
                    if selection.contains(option.label) {
                        Image(systemName: "checkmark")
                            .fontWeight(.semibold)
                            .foregroundStyle(Theme.accent)
                    }
                }
                .contentShape(.rect)
            }
            .accessibilityAddTraits(selection.contains(option.label) ? .isSelected : [])
        }
        .scrollContentBackground(.hidden)
        .background(Theme.ground)
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
    }

    private func toggle(_ label: String) {
        if selection.contains(label) {
            selection.removeAll { $0 == label }
        } else {
            let order = options.map(\.label)
            selection = (selection + [label]).sorted {
                (order.firstIndex(of: $0) ?? .max) < (order.firstIndex(of: $1) ?? .max)
            }
        }
    }
}
