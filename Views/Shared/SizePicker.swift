import SwiftUI

/// Pick one size from the standard groups or your own sizes. Your own sizes can be added and swiped away.
@available(iOS 26.0, *)
struct SizePicker: View {
    @Binding var selection: String

    @Environment(\.dismiss) private var dismiss
    @AppStorage(TagLists.customSizesKey) private var customSizesStored = ""
    @State private var addingSize = false
    @State private var newSize = ""

    private var customSizes: [String] { TagLists.decode(customSizesStored) }

    var body: some View {
        List {
            Section {
                row("None", value: "")
            }

            Section("Your sizes") {
                ForEach(customSizes.map { "custom|\($0)" }, id: \.self) { key in
                    let size = String(key.split(separator: "|").last ?? "")
                    row(size, value: size)
                }
                .onDelete { offsets in
                    var list = customSizes
                    list.remove(atOffsets: offsets)
                    customSizesStored = TagLists.encode(list)
                }
                Button("Add Size", systemImage: "plus") {
                    newSize = ""
                    addingSize = true
                }
            }

            ForEach(SizeGroup.allCases) { group in
                Section(group.rawValue) {
                    // Each row's identity includes its group, so no two rows in the list share one.
                    ForEach(group.sizes.map { "\(group.rawValue)|\($0)" }, id: \.self) { key in
                        let size = String(key.split(separator: "|").last ?? "")
                        row(size, value: size)
                    }
                }
            }
        }
        .scrollContentBackground(.hidden)
        .background(Theme.ground)
        .navigationTitle("Size")
        .navigationBarTitleDisplayMode(.inline)
        .alert("Add Size", isPresented: $addingSize) {
            TextField("Size, e.g. 30R or EU 38", text: $newSize)
            Button("Cancel", role: .cancel) {}
            Button("Add") { addSize() }
        }
    }

    private func addSize() {
        let trimmed = newSize.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        customSizesStored = TagLists.encode(TagLists.adding(trimmed, to: customSizes))
        selection = trimmed
    }

    private func row(_ label: String, value: String) -> some View {
        Button {
            selection = value
            dismiss()
        } label: {
            HStack {
                Text(label)
                    .foregroundStyle(Theme.ink)
                Spacer()
                if selection == value {
                    Image(systemName: "checkmark")
                        .fontWeight(.semibold)
                        .foregroundStyle(Theme.accent)
                }
            }
            .contentShape(.rect)
        }
        .accessibilityAddTraits(selection == value ? .isSelected : [])
    }
}
