import SwiftUI

/// App settings, shown as a sheet from the Wardrobe toolbar.
/// Backup buttons are placeholders until Build step 10.
@available(iOS 26.0, *)
struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage("saveCameraPhotosToLibrary") private var saveToPhotos = true

    private var appVersion: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0"
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Toggle("Also save to Photos", isOn: $saveToPhotos)
                } header: {
                    Text("Camera")
                } footer: {
                    Text("Photos you take in the app are also kept in your Photos library.")
                }

                Section {
                    LabeledContent("Last backed up", value: "Never")
                    Button("Export Backup…", systemImage: "square.and.arrow.up") {}
                        .disabled(true)
                    Button("Restore from Backup…", systemImage: "square.and.arrow.down") {}
                        .disabled(true)
                } header: {
                    Text("Backup")
                } footer: {
                    Text("Saves every item and photo as one file in Files or iCloud Drive. Restoring replaces everything on this device.")
                }

                Section("About") {
                    LabeledContent("Version", value: appVersion)
                }
            }
            .scrollContentBackground(.hidden)
            .background(Theme.ground)
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done", systemImage: "checkmark") {
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    if #available(iOS 26.0, *) {
        SettingsView()
    }
}
