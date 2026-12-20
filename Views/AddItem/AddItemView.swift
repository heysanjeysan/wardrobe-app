import SwiftUI
import SwiftData

/// A photo waiting to become an item. Used to open the Add Item sheet.
struct PendingPhoto: Identifiable {
    let id = UUID()
    let image: UIImage
}

/// The New Item sheet: the chosen photo, then the full tag form. Only the type is required.
@available(iOS 26.0, *)
struct AddItemView: View {
    let photo: PendingPhoto

    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    /// The item being filled in. It's only added to the wardrobe when Save is tapped.
    @State private var draft = WardrobeItem(type: .other)
    @State private var type: ItemType?
    @State private var image: UIImage?
    @State private var saveError: String?

    /// The photo as it will be saved, including any rotation.
    private var currentImage: UIImage { image ?? photo.image }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Image(uiImage: currentImage)
                        .resizable()
                        .scaledToFit()
                        .frame(maxWidth: .infinity, maxHeight: 280)
                        .clipShape(.rect(cornerRadius: 20))
                        .accessibilityLabel("Chosen photo")

                    HStack {
                        Button("Rotate Left", systemImage: "rotate.left") { rotate(clockwise: false) }
                        Spacer()
                        Button("Rotate Right", systemImage: "rotate.right") { rotate(clockwise: true) }
                    }
                    .buttonStyle(.bordered)
                }
                .listRowBackground(Color.clear)

                Section {
                    Picker("Type", selection: $type) {
                        Text("Choose").tag(ItemType?.none)
                        ForEach(ItemType.allCases) { option in
                            Text(option.label).tag(Optional(option))
                        }
                    }
                } footer: {
                    Text("Type is required. Everything else is optional and can be changed later.")
                }

                ItemTagSections(item: draft)
            }
            .scrollContentBackground(.hidden)
            .background(Theme.ground)
            .navigationTitle("New Item")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", systemImage: "xmark") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", systemImage: "checkmark") { save() }
                        .disabled(type == nil)
                }
            }
            .alert("Couldn't save the photo", isPresented: Binding(
                get: { saveError != nil },
                set: { if !$0 { saveError = nil } }
            )) {
                Button("OK") { saveError = nil }
            } message: {
                Text(saveError ?? "")
            }
        }
    }

    private func save() {
        guard let type else { return }
        draft.type = type.rawValue
        draft.brand = draft.brand.trimmingCharacters(in: .whitespacesAndNewlines)
        draft.createdAt = .now
        do {
            draft.originalImage = try ImageStore.saveOriginal(currentImage, id: draft.id)
        } catch {
            saveError = error.localizedDescription
            return
        }
        modelContext.insert(draft)
        try? modelContext.save()
        dismiss()
    }

    private func rotate(clockwise: Bool) {
        image = ImageStore.rotatedQuarterTurn(currentImage, clockwise: clockwise)
    }
}
