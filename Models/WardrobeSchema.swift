import Foundation
import SwiftData

/// Version 1 of the saved data. When a model changes, add a `WardrobeSchemaV2` and a migration stage,
/// so existing wardrobes upgrade instead of breaking.
@available(iOS 26.0, *)
enum WardrobeSchemaV1: VersionedSchema {
    static let versionIdentifier = Schema.Version(1, 0, 0)
    static var models: [any PersistentModel.Type] { [WardrobeItem.self] }
}

@available(iOS 26.0, *)
enum WardrobeMigrationPlan: SchemaMigrationPlan {
    static var schemas: [any VersionedSchema.Type] { [WardrobeSchemaV1.self] }
    static var stages: [MigrationStage] { [] }
}

/// The one shared database for the app.
@available(iOS 26.0, *)
enum WardrobeStore {
    static let container: ModelContainer = {
        do {
            return try ModelContainer(
                for: Schema(versionedSchema: WardrobeSchemaV1.self),
                migrationPlan: WardrobeMigrationPlan.self
            )
        } catch {
            fatalError("Could not open the wardrobe database: \(error)")
        }
    }()
}
