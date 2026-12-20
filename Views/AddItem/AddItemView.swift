import SwiftUI
import SwiftData

/// A photo waiting to become an item. Used to open the Add Item sheet.
struct PendingPhoto: Identifiable {
    let id = UUID()
    let image: UIImage
}

/// The New Item sheet: shows the chosen photo and asks for the type (required) and brand.
/// The full tag form arrives in Build step 3.
@available(iOS 26.0, *)
struct AddItemView: View {
    let photo: PendingPhoto

    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var image: UIImage?
    @State private var type: ItemType?
    @State private var brand = ""
    @State private var saveError: String?
    @FocusState private var brandFocused: Bool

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

                Section("Details") {
                    Picker("Type", selection: $type) {
                        Text("Choose").tag(ItemType?.none)
                        ForEach(ItemType.allCases) { option in
                            Text(option.label).tag(Optional(option))
                        }
                    }
                    TextField("Brand", text: $brand, prompt: Text("Brand (optional)"))
                        .textInputAutocapitalization(.words)
                        .autocorrectionDisabled()
                        .focused($brandFocused)
                        .submitLabel(.done)
                        .onSubmit { brandFocused = false }
                }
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
        let item = WardrobeItem(type: type, brand: brand.trimmingCharacters(in: .whitespacesAndNewlines))
        do {
            item.originalImage = try ImageStore.saveOriginal(currentImage, id: item.id)
        } catch {
            saveError = error.localizedDescription
            return
        }
        modelContext.insert(item)
        try? modelContext.save()
        dismiss()
    }

    private func rotate(clockwise: Bool) {
        image = ImageStore.rotatedQuarterTurn(currentImage, clockwise: clockwise)
    }
}
