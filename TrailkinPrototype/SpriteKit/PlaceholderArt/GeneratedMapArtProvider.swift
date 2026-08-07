import SpriteKit
#if canImport(UIKit)
import UIKit
#endif

enum MapArtProviderFactory {
    static func configured() -> any MapAssetProviding {
        #if DEBUG
        if ProcessInfo.processInfo.arguments.contains("-UseFallbackMapArt") {
            return PlaceholderMapArtFactory()
        }
        #endif
        return GeneratedMapArtProvider()
    }
}

/// Generated textures are presentation-only and deliberately sit behind this provider.
/// A missing image always resolves to the original programmer-art implementation.
struct GeneratedMapArtProvider: MapAssetProviding {
    typealias TextureLoader = (String) -> SKTexture?

    enum AssetName {
        static let worldBase = "WorldMapFirstLandBase"
        static let winterwildsBase = "WinterwildsRegionMapBase"
        static let sipoMarker = "SipoMapMarker"
    }

    private let fallback: any MapAssetProviding
    private let textureLoader: TextureLoader
    private let ink = SKColor(red: 0.10, green: 0.10, blue: 0.09, alpha: 1)
    private let cream = SKColor(red: 0.96, green: 0.89, blue: 0.72, alpha: 1)
    private let gold = SKColor(red: 0.98, green: 0.69, blue: 0.25, alpha: 1)
    private let frost = SKColor(red: 0.76, green: 0.91, blue: 0.96, alpha: 1)

    init(
        fallback: any MapAssetProviding = PlaceholderMapArtFactory(),
        bundle: Bundle = .main
    ) {
        self.fallback = fallback
        self.textureLoader = { assetName in
            #if canImport(UIKit)
            guard let image = UIImage(named: assetName, in: bundle, compatibleWith: nil) else { return nil }
            return SKTexture(image: image)
            #else
            return nil
            #endif
        }
    }

    init(
        fallback: any MapAssetProviding = PlaceholderMapArtFactory(),
        textureLoader: @escaping TextureLoader
    ) {
        self.fallback = fallback
        self.textureLoader = textureLoader
    }

    func worldBackdrop(in bounds: CGRect) -> SKNode {
        guard let sprite = generatedSprite(
            named: AssetName.worldBase,
            size: bounds.size,
            position: CGPoint(x: bounds.midX, y: bounds.midY),
            nodeName: "generated-world-backdrop"
        ) else {
            let node = fallback.worldBackdrop(in: bounds)
            node.name = "fallback-world-backdrop"
            return node
        }
        return sprite
    }

    func connection(
        from start: CGPoint,
        to end: CGPoint,
        style: RegionPathStyle,
        lockedAppearance: LockedPathAppearance,
        state: RegionConnectionState
    ) -> SKNode {
        guard state == .available || state == .revealedFuture else { return SKNode() }
        let path = curvedPath(from: start, to: end, bend: style == .forestRoad ? 0.12 : 0.08)
        let roadLight = SKShapeNode(path: path)
        roadLight.strokeColor = state == .available ? gold.withAlphaComponent(0.34) : frost.withAlphaComponent(0.24)
        roadLight.lineWidth = state == .available ? 7 : 5
        roadLight.glowWidth = state == .available ? 2 : 0
        roadLight.lineCap = .round
        roadLight.name = "illustrated-road-state"
        return roadLight
    }

    func regionMarker(_ definition: RegionDefinition, state: RegionMapState) -> SKNode {
        let root = SKNode()
        root.name = "illustrated-region-label"

        let hitTarget = SKShapeNode(ellipseOf: CGSize(width: 148, height: 76))
        hitTarget.fillColor = .white
        hitTarget.strokeColor = .clear
        hitTarget.alpha = 0.001
        root.addChild(hitTarget)

        let shadow = label(definition.name, size: 19, color: ink.withAlphaComponent(0.92))
        shadow.position = CGPoint(x: 2, y: -2)
        root.addChild(shadow)

        let titleColor: SKColor = switch definition.biome {
        case .winter: ink.withAlphaComponent(0.92)
        case .mountain: frost
        case .ocean: frost
        default: cream
        }
        let title = label(definition.name, size: 19, color: titleColor)
        root.addChild(title)

        if let statusText = statusText(for: state) {
            let status = label(statusText, size: 10, color: state == .active ? gold : titleColor.withAlphaComponent(0.86))
            status.position = CGPoint(x: 0, y: -19)
            root.addChild(status)
        }

        if state == .active { root.addChild(activeFlag()) }
        if state == .completed { root.addChild(completionEmblem()) }
        if state == .locked || state == .inaccessible || state == .future {
            root.addChild(fogWisps())
        }
        return root
    }

    func greatTreeDenLandmark() -> SKNode {
        let root = SKNode()
        root.name = "illustrated-great-tree-landmark"

        let touchArea = SKShapeNode(ellipseOf: CGSize(width: 126, height: 150))
        touchArea.fillColor = .white
        touchArea.strokeColor = .clear
        touchArea.alpha = 0.001
        root.addChild(touchArea)

        let halo = SKShapeNode(ellipseOf: CGSize(width: 88, height: 62))
        halo.fillColor = gold.withAlphaComponent(0.05)
        halo.strokeColor = gold.withAlphaComponent(0.32)
        halo.lineWidth = 2
        halo.glowWidth = 5
        halo.position = CGPoint(x: 0, y: 5)
        root.addChild(halo)

        let name = label("Great Tree Den", size: 12, color: cream)
        name.position = CGPoint(x: 0, y: -68)
        root.addChild(name)
        return root
    }

    func regionalBackdrop(in bounds: CGRect) -> SKNode {
        guard let sprite = generatedSprite(
            named: AssetName.winterwildsBase,
            size: bounds.size,
            position: CGPoint(x: bounds.midX, y: bounds.midY),
            nodeName: "generated-winterwilds-backdrop"
        ) else {
            let node = fallback.regionalBackdrop(in: bounds)
            node.name = "fallback-winterwilds-backdrop"
            return node
        }
        return sprite
    }

    func routeSegment(from start: CGPoint, to end: CGPoint, state: RouteNodeState) -> SKNode {
        let root = SKNode()
        let path = curvedPath(from: start, to: end, bend: 0.10)

        let trail = SKShapeNode(path: path)
        trail.lineCap = .round
        trail.strokeColor = switch state {
        case .active: gold.withAlphaComponent(0.68)
        case .available: cream.withAlphaComponent(0.34)
        case .complete, .replayable: frost.withAlphaComponent(0.40)
        case .locked: ink.withAlphaComponent(0.16)
        }
        trail.lineWidth = state == .active ? 8 : 5
        trail.glowWidth = state == .active ? 2 : 0
        root.addChild(trail)
        return root
    }

    func routeNode(_ definition: RouteNodeDefinition, state: RouteNodeState) -> SKNode {
        let root = SKNode()

        // The illustrated gate already communicates the regional trailhead. Keeping
        // it unlabeled leaves room for Sipo when progress is at the segment origin.
        guard definition.adventureID != nil else { return root }

        let touchTarget = SKShapeNode(ellipseOf: CGSize(width: 150, height: 92))
        touchTarget.fillColor = .white
        touchTarget.strokeColor = .clear
        touchTarget.alpha = 0.001
        root.addChild(touchTarget)

        let titleText = definition.adventureID.map { GameContent.adventure($0).name } ?? definition.name
        let shadow = label(titleText, size: 16, color: ink.withAlphaComponent(0.94))
        shadow.position = CGPoint(x: 2, y: -36)
        root.addChild(shadow)
        let title = label(titleText, size: 16, color: cream)
        title.position = CGPoint(x: 0, y: -34)
        root.addChild(title)

        if definition.id == .frostpeakAscent {
            let summit = label("Frostpeak Summit", size: 11, color: frost)
            summit.position = CGPoint(x: 0, y: -51)
            root.addChild(summit)
        } else {
            let stateLabel = label(routeStatusText(for: state), size: 9, color: state == .active ? gold : frost)
            stateLabel.position = CGPoint(x: 0, y: -50)
            root.addChild(stateLabel)
        }

        if state == .active { root.addChild(activeFlag(position: CGPoint(x: 48, y: 12))) }
        if state == .locked { root.alpha = 0.70 }
        return root
    }

    func sipoExpeditionMarker(name: String) -> SKNode {
        guard let texture = textureLoader(AssetName.sipoMarker) else {
            let node = fallback.sipoExpeditionMarker(name: name)
            node.name = "fallback-sipo-marker"
            return node
        }
        texture.filteringMode = .nearest
        let root = SKNode()
        root.name = "generated-sipo-marker"
        let sprite = SKSpriteNode(texture: texture)
        sprite.size = CGSize(width: 96, height: 96)
        root.addChild(sprite)
        let nameLabel = label(name, size: 11, color: cream)
        nameLabel.position = CGPoint(x: 0, y: -47)
        root.addChild(nameLabel)
        return root
    }

    private func generatedSprite(
        named assetName: String,
        size: CGSize,
        position: CGPoint,
        nodeName: String
    ) -> SKSpriteNode? {
        guard let texture = textureLoader(assetName) else { return nil }
        texture.filteringMode = .linear
        let sprite = SKSpriteNode(texture: texture)
        sprite.size = size
        sprite.position = position
        sprite.name = nodeName
        return sprite
    }

    private func statusText(for state: RegionMapState) -> String? {
        switch state {
        case .active: "ACTIVE EXPEDITION"
        case .completed: "COMPLETE"
        case .locked: "LOCKED"
        case .inaccessible: "PASS CLOSED"
        case .future: "FUTURE JOURNEY"
        case .unlocked: nil
        }
    }

    private func routeStatusText(for state: RouteNodeState) -> String {
        switch state {
        case .locked: "TRAIL HIDDEN"
        case .available: "AVAILABLE"
        case .active: "CURRENT TRAIL"
        case .complete: "COMPLETE"
        case .replayable: "REPLAYABLE"
        }
    }

    private func label(_ text: String, size: CGFloat, color: SKColor) -> SKLabelNode {
        let label = SKLabelNode(text: text)
        label.fontName = "AvenirNextCondensed-Bold"
        label.fontSize = size
        label.fontColor = color
        label.horizontalAlignmentMode = .center
        label.verticalAlignmentMode = .center
        return label
    }

    private func activeFlag(position: CGPoint = CGPoint(x: 62, y: 13)) -> SKNode {
        let root = SKNode()
        root.position = position
        let pole = SKShapeNode(rectOf: CGSize(width: 3, height: 31))
        pole.fillColor = cream
        pole.strokeColor = ink
        pole.lineWidth = 1
        root.addChild(pole)

        let flagPath = CGMutablePath()
        flagPath.move(to: CGPoint(x: 1, y: 14))
        flagPath.addLine(to: CGPoint(x: 20, y: 9))
        flagPath.addLine(to: CGPoint(x: 1, y: 2))
        flagPath.closeSubpath()
        let flag = SKShapeNode(path: flagPath)
        flag.fillColor = gold
        flag.strokeColor = ink
        flag.lineWidth = 1
        root.addChild(flag)
        return root
    }

    private func completionEmblem() -> SKNode {
        let emblem = SKShapeNode(circleOfRadius: 11)
        emblem.fillColor = SKColor(red: 0.30, green: 0.58, blue: 0.36, alpha: 0.92)
        emblem.strokeColor = cream
        emblem.lineWidth = 2
        emblem.position = CGPoint(x: 60, y: 12)
        let check = label("✓", size: 12, color: cream)
        check.position = CGPoint(x: 0, y: 1)
        emblem.addChild(check)
        return emblem
    }

    private func fogWisps() -> SKNode {
        let root = SKNode()
        for (offset, width, alpha) in [(-24.0, 52.0, 0.20), (8.0, 64.0, 0.16), (36.0, 38.0, 0.12)] {
            let wisp = SKShapeNode(ellipseOf: CGSize(width: width, height: 10))
            wisp.fillColor = frost.withAlphaComponent(alpha)
            wisp.strokeColor = .clear
            wisp.position = CGPoint(x: offset, y: 14 + abs(offset).truncatingRemainder(dividingBy: 12))
            root.addChild(wisp)
        }
        return root
    }

    private func curvedPath(from start: CGPoint, to end: CGPoint, bend: CGFloat) -> CGPath {
        let dx = end.x - start.x
        let dy = end.y - start.y
        let length = max(1, hypot(dx, dy))
        let normal = CGVector(dx: -dy / length, dy: dx / length)
        let offset = length * bend
        let path = CGMutablePath()
        path.move(to: start)
        path.addCurve(
            to: end,
            control1: CGPoint(x: start.x + dx * 0.33 + normal.dx * offset, y: start.y + dy * 0.33 + normal.dy * offset),
            control2: CGPoint(x: start.x + dx * 0.67 - normal.dx * offset * 0.45, y: start.y + dy * 0.67 - normal.dy * offset * 0.45)
        )
        return path
    }
}
