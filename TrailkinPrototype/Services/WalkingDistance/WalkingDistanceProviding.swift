import Foundation

public protocol WalkingDistanceProviding: Sendable {
    func fetchNewDistanceMeters() async throws -> Double
}

public actor DebugWalkingDistanceProvider: WalkingDistanceProviding {
    private var queuedDistanceMeters = 0.0

    public init() {}

    public func enqueue(_ distanceMeters: Double) {
        queuedDistanceMeters += max(0, distanceMeters)
    }

    public func fetchNewDistanceMeters() async throws -> Double {
        let distance = queuedDistanceMeters
        queuedDistanceMeters = 0
        return distance
    }
}

