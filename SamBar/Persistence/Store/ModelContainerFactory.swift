import Foundation
import OSLog
import Security
import SwiftData

/// Builds the one `ModelContainer` the app uses, degrading rather than crashing:
/// iCloud-synced store → local store → in-memory store.
enum ModelContainerFactory {
    static let cloudContainerID = "iCloud.com.samb.SamBar"

    /// Whether this build was signed with the iCloud entitlement
    /// (CI and ad-hoc builds are not, and keep settings on this Mac).
    static var canSyncWithICloud: Bool {
        guard let task = SecTaskCreateFromSelf(nil) else { return false }
        let key = "com.apple.developer.icloud-container-identifiers" as CFString
        let value = SecTaskCopyValueForEntitlement(task, key, nil)
        return (value as? [String])?.contains(cloudContainerID) == true
    }

    static func make(syncWithICloud: Bool) -> ModelContainer {
        let schema = Schema(versionedSchema: SamBarSchemaV1.self)
        let cloud: ModelConfiguration.CloudKitDatabase =
            syncWithICloud && canSyncWithICloud ? .private(cloudContainerID) : .none

        let attempts: [ModelConfiguration] = [
            ModelConfiguration("SamBar", schema: schema, cloudKitDatabase: cloud),
            ModelConfiguration("SamBar", schema: schema, cloudKitDatabase: .none),
            ModelConfiguration("SamBar", schema: schema, isStoredInMemoryOnly: true),
        ]
        for configuration in attempts {
            do {
                return try ModelContainer(
                    for: schema,
                    migrationPlan: SamBarMigrationPlan.self,
                    configurations: configuration
                )
            } catch {
                Logger.persistence.error("Store \(configuration.name) failed to open: \(error)")
            }
        }
        preconditionFailure("Even an in-memory SwiftData store could not be created")
    }
}
