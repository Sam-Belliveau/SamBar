import Foundation
import SwiftData

/// A settings section that should exist exactly once.
///
/// CloudKit can deliver a copy created on another Mac, briefly leaving two rows.
/// Every device resolves that the same way — oldest `createdAt`, then smallest
/// `tieBreaker` — so the devices agree on the survivor instead of deleting each
/// other's copy.
protocol SingletonModel: PersistentModel {
    var createdAt: Date { get }
    var tieBreaker: String { get }
    init()
}

extension SingletonModel {
    static func survivorOrder(_ lhs: Self, _ rhs: Self) -> Bool {
        (lhs.createdAt, lhs.tieBreaker) < (rhs.createdAt, rhs.tieBreaker)
    }
}
