import CoreGraphics

enum DenLayout {
    static func point(x: CGFloat, y: CGFloat, in size: CGSize) -> CGPoint {
        CGPoint(x: size.width * x, y: size.height * y)
    }

    static func objectScale(in size: CGSize) -> CGFloat {
        min(max(size.width / 390, 0.78), 1.2)
    }

    static let zoneAnchors: [DenZone: CGPoint] = [
        .bedNook: CGPoint(x: 0.22, y: 0.56),
        .shelves: CGPoint(x: 0.76, y: 0.62),
        .waterFeature: CGPoint(x: 0.23, y: 0.28),
        .workshop: CGPoint(x: 0.74, y: 0.37),
        .storage: CGPoint(x: 0.79, y: 0.52),
        .rug: CGPoint(x: 0.50, y: 0.32),
        .bowls: CGPoint(x: 0.36, y: 0.42),
        .lanterns: CGPoint(x: 0.66, y: 0.69),
        .companionArea: CGPoint(x: 0.49, y: 0.45),
        .trailEntrance: CGPoint(x: 0.50, y: 0.16)
    ]
}

