import Foundation

/// Picks verses for Infinite mode: a fresh random verse every round, unrelated to the daily shuffle.
/// Uses any random generator, so tests can pass a seeded one.
enum InfinitePuzzle {
    /// A random verse from `references` that is not in `excluded`
    /// (e.g. the round just played and today's daily verse, so Infinite never spoils the daily puzzle).
    /// Falls back to any verse if everything is excluded.
    static func randomReference<G: RandomNumberGenerator>(
        from references: [Reference],
        excluding excluded: Set<Reference> = [],
        using rng: inout G
    ) -> Reference {
        precondition(!references.isEmpty, "InfinitePuzzle needs at least one verse")
        if references.contains(where: { !excluded.contains($0) }) {
            while true {
                let pick = references.randomElement(using: &rng)!
                if !excluded.contains(pick) { return pick }
            }
        }
        return references.randomElement(using: &rng)!
    }
}
