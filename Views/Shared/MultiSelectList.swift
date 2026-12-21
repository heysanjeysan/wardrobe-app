import SwiftUI

/// A list of options with checkmarks, for picking several (occasions). Done goes back.
/// Selected labels are kept in the order of the options.
/// Pass `editableList` to let people add options and swipe to remove them.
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
    var editableList: Binding<[String]>? = nil

    @Environment(\.dismiss) private var dismiss
    @State private var addingOption = false
    @State private var newOption = ""

    /// Options plus anything selected that's no longer in the list, so nothing silently disappears.
    private var shownOptions: [Option] {
        let labels = options.map { $0.label }
        let extras = selection.filter { !labels.contains($0) }.map { Option(label: $0) }
        return options + extras
    }

    var body: some View {
        List {
            ForEach(shownOptions) { option in
                row(for: option)
            }
            .onDelete(perform: editableList == nil ? nil : { offsets in delete(at: offsets) })

            if editableList != nil {
                Section {
                    Button("Add \(title)", systemImage: "plus") {
                        newOption = ""
                        addingOption = true
                    }
                } footer: {
                    Text("Pick as many as you like. Swipe left on one to remove it from the list.")
                }
            }
        }
        .scrollContentBackground(.hidden)
        .background(Theme.ground)
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Done", systemImage: "checkmark") { dismiss() }
            }
        }
        .alert("Add \(title)", isPresented: $addingOption) {
            TextField(title, text: $newOption)
            Button("Cancel", role: .cancel) {}
            Button("Add") { add() }
        }
    }

    private func row(for option: Option) -> some View {
        Button {
            toggle(option.label)
        } label: {
            HStack(spacing: 12) {
                if let swatch = option.swatch {
                    Circle()
                        .fill(swatch)
                        .overlay(Circle().strokeBorder(Color.secondary.opacity(0.4), lineWidth: 1))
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

    private func toggle(_ label: String) {
        if selection.contains(label) {
            selection.removeAll { $0 == label }
        } else {
            let order: [String] = shownOptions.map { $0.label }
            let updated: [String] = selection + [label]
            selection = order.filter { updated.contains($0) }
        }
    }

    private func add() {
        guard let editableList else { return }
        let before = editableList.wrappedValue
        let after = TagLists.adding(newOption, to: before)
        editableList.wrappedValue = after
        if let added = after.last, after.count > before.count, !selection.contains(added) {
            selection.append(added)
        }
    }

    /// Removes options from the list. Items that already use them keep the label.
    private func delete(at offsets: IndexSet) {
        guard let editableList else { return }
        let labels = offsets.map { shownOptions[$0].label }
        editableList.wrappedValue.removeAll { labels.contains($0) }
    }
}
