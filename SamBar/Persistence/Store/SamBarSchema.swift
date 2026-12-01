import SwiftData

/// Version 1 of the persisted schema. New fields with default values migrate
/// automatically; anything else gets a `SchemaV2` and a migration stage.
enum SamBarSchemaV1: VersionedSchema {
    static let versionIdentifier = Schema.Version(1, 0, 0)

    static var models: [any PersistentModel.Type] {
        [
            GeneralSettings.self,
            StyleSettings.self,
            DesktopSettings.self,
            CalendarSettings.self,
            DesktopGroup.self,
            AssignmentRule.self,
        ]
    }
}

enum SamBarMigrationPlan: SchemaMigrationPlan {
    static var schemas: [any VersionedSchema.Type] { [SamBarSchemaV1.self] }
    static var stages: [MigrationStage] { [] }
}
