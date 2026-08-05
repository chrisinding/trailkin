import SpriteKit

enum CompanionAnimationState: String, CaseIterable {
    case idle, blink, tailWag, celebrate, sleep, reactToTap
}

struct DenSceneRenderState: Equatable {
    var builtObjectIDs: Set<DenObjectID>
    var dayPhase: DayPhase
    var companionName: String
    var celebrationToken: Int
    var reducedMotion: Bool
    var winterHavenUnlocked: Bool
}

final class DenScene: SKScene {
    var onZoneTapped: ((DenZone) -> Void)?
    var onCompanionTapped: (() -> Void)?

    private let art = PlaceholderPixelArtFactory()
    private var renderState = DenSceneRenderState(
        builtObjectIDs: GameContent.initiallyBuiltDenObjects,
        dayPhase: .day,
        companionName: "Sipo",
        celebrationToken: 0,
        reducedMotion: false,
        winterHavenUnlocked: false
    )
    private var contentRoot = SKNode()
    private var lastCelebrationToken = 0

    override init(size: CGSize = CGSize(width: 390, height: 700)) {
        super.init(size: size)
        scaleMode = .resizeFill
        anchorPoint = .zero
        backgroundColor = .clear
    }

    required init?(coder aDecoder: NSCoder) { super.init(coder: aDecoder) }

    override func didMove(to view: SKView) {
        view.ignoresSiblingOrder = true
        rebuild()
    }

    override func didChangeSize(_ oldSize: CGSize) { rebuild() }

    func apply(_ state: DenSceneRenderState) {
        let shouldRebuild = state.builtObjectIDs != renderState.builtObjectIDs || state.dayPhase != renderState.dayPhase || state.winterHavenUnlocked != renderState.winterHavenUnlocked || state.reducedMotion != renderState.reducedMotion
        let shouldCelebrate = state.celebrationToken != lastCelebrationToken
        renderState = state
        if shouldRebuild { rebuild() }
        if shouldCelebrate {
            lastCelebrationToken = state.celebrationToken
            celebrate()
        }
    }

    private func rebuild() {
        removeAllChildren()
        contentRoot = SKNode()
        addChild(contentRoot)
        backgroundColor = background(for: renderState.dayPhase)

        let tree = art.giantTree(size: size)
        tree.zPosition = 0
        contentRoot.addChild(tree)

        addTrail()
        addDecorations()
        addDenObjects()
        addCompanion()
        addAmbientParticles()
        addWinterHavenMarker()
    }

    private func addDenObjects() {
        let scale = DenLayout.objectScale(in: size)
        for definition in GameContent.denObjects {
            guard let anchor = DenLayout.zoneAnchors[definition.zone] else { continue }
            let isBuilt = renderState.builtObjectIDs.contains(definition.id)
            if isBuilt {
                let node = art.object(definition.id, scale: scale, night: renderState.dayPhase == .night)
                node.position = DenLayout.point(x: anchor.x, y: anchor.y, in: size)
                node.zPosition = 8 + anchor.y
                recursivelyName(node, "zone:\(definition.zone.rawValue)")
                contentRoot.addChild(node)
            } else if [.mossyWaterHole, .woodenShelves, .explorerWorkbench, .frostfireHearth].contains(definition.id) {
                let zone = art.emptyZone(definition.zone, scale: scale)
                zone.position = DenLayout.point(x: anchor.x, y: anchor.y, in: size)
                zone.zPosition = 6
                contentRoot.addChild(zone)
            }
        }
    }

    private func addCompanion() {
        let sleeping = renderState.dayPhase == .night
        let node = art.sipo(scale: DenLayout.objectScale(in: size) * 0.92, sleeping: sleeping)
        let anchor = DenLayout.zoneAnchors[.companionArea] ?? CGPoint(x: 0.5, y: 0.45)
        node.position = DenLayout.point(x: anchor.x, y: anchor.y, in: size)
        node.zPosition = 30
        node.name = "companion"
        contentRoot.addChild(node)
        if !renderState.reducedMotion, !sleeping {
            node.run(.repeatForever(.sequence([.wait(forDuration: 2.6), .moveBy(x: 0, y: 3, duration: 0.22), .moveBy(x: 0, y: -3, duration: 0.22)])), withKey: "idle")
            if let tail = node.childNode(withName: "//companionTail") {
                tail.run(.repeatForever(.sequence([.rotate(toAngle: 0.65, duration: 0.14), .rotate(toAngle: 0.12, duration: 0.14), .wait(forDuration: 1.8)])))
            }
            node.enumerateChildNodes(withName: "//companionEye") { eye, _ in
                eye.run(.repeatForever(.sequence([.wait(forDuration: 3.2), .scaleY(to: 0.12, duration: 0.06), .scaleY(to: 1, duration: 0.08)])))
            }
        }
    }

    private func addTrail() {
        let trail = SKSpriteNode(color: SKColor(red: 0.47, green: 0.34, blue: 0.20, alpha: 1), size: CGSize(width: size.width * 0.23, height: size.height * 0.27))
        trail.position = DenLayout.point(x: 0.5, y: 0.08, in: size)
        trail.zPosition = 2
        trail.name = "zone:\(DenZone.trailEntrance.rawValue)"
        contentRoot.addChild(trail)
        for offset in [-0.06, 0, 0.06] {
            let stone = SKSpriteNode(color: .gray, size: CGSize(width: 31, height: 13))
            stone.position = DenLayout.point(x: 0.5 + offset, y: 0.14 + abs(offset), in: size)
            stone.zPosition = 3
            contentRoot.addChild(stone)
        }
    }

    private func addDecorations() {
        let scale = DenLayout.objectScale(in: size)
        for point in [CGPoint(x: 0.11, y: 0.20), CGPoint(x: 0.88, y: 0.24), CGPoint(x: 0.13, y: 0.68), CGPoint(x: 0.86, y: 0.73)] {
            let flower = art.flower(color: point.x > 0.5 ? .systemPink : .systemYellow)
            flower.setScale(scale)
            flower.position = DenLayout.point(x: point.x, y: point.y, in: size)
            flower.zPosition = 5
            contentRoot.addChild(flower)
        }
        for point in [CGPoint(x: 0.14, y: 0.34), CGPoint(x: 0.9, y: 0.42)] {
            let mushroom = art.mushroom()
            mushroom.setScale(scale)
            mushroom.position = DenLayout.point(x: point.x, y: point.y, in: size)
            mushroom.zPosition = 5
            contentRoot.addChild(mushroom)
        }
    }

    private func addAmbientParticles() {
        let emitter = SKEmitterNode()
        emitter.particleBirthRate = renderState.reducedMotion ? 0 : (renderState.dayPhase == .night ? 5 : 2)
        emitter.particleLifetime = 5
        emitter.particlePositionRange = CGVector(dx: size.width * 0.8, dy: size.height * 0.55)
        emitter.particleColor = renderState.dayPhase == .night ? .systemYellow : .white
        emitter.particleColorBlendFactor = 1
        emitter.particleAlpha = 0.55
        emitter.particleAlphaSpeed = -0.1
        emitter.particleScale = 0.035
        emitter.particleSpeed = 8
        emitter.particleSpeedRange = 6
        emitter.emissionAngle = .pi / 2
        emitter.position = DenLayout.point(x: 0.5, y: 0.4, in: size)
        emitter.zPosition = 50
        contentRoot.addChild(emitter)
    }

    private func addWinterHavenMarker() {
        let marker = SKLabelNode(text: renderState.winterHavenUnlocked ? "❄ Winter Haven Open" : "◇ Winter Haven")
        marker.fontName = "AvenirNext-DemiBold"
        marker.fontSize = max(12, size.width * 0.034)
        marker.fontColor = renderState.winterHavenUnlocked ? .white : SKColor(white: 0.65, alpha: 1)
        marker.position = DenLayout.point(x: 0.5, y: 0.80, in: size)
        marker.zPosition = 60
        contentRoot.addChild(marker)
    }

    private func celebrate() {
        guard let sipo = childNode(withName: "//companion") else { return }
        sipo.removeAction(forKey: "celebrate")
        let action: SKAction
        if renderState.reducedMotion {
            action = .sequence([.fadeAlpha(to: 0.65, duration: 0.12), .fadeAlpha(to: 1, duration: 0.12)])
        } else {
            action = .sequence([.moveBy(x: 0, y: 18, duration: 0.16), .moveBy(x: 0, y: -18, duration: 0.18), .rotate(byAngle: 0.12, duration: 0.1), .rotate(byAngle: -0.12, duration: 0.1)])
        }
        sipo.run(action, withKey: "celebrate")
        for offset in [-28.0, 0, 28] {
            let sparkle = SKLabelNode(text: "✦")
            sparkle.fontSize = 20
            sparkle.fontColor = .systemYellow
            sparkle.position = CGPoint(x: sipo.position.x + offset, y: sipo.position.y + 65)
            sparkle.zPosition = 70
            contentRoot.addChild(sparkle)
            sparkle.run(.sequence([.group([.moveBy(x: 0, y: 24, duration: 0.5), .fadeOut(withDuration: 0.5)]), .removeFromParent()]))
        }
    }

    private func background(for phase: DayPhase) -> SKColor {
        switch phase {
        case .dawn: SKColor(red: 0.46, green: 0.35, blue: 0.39, alpha: 1)
        case .day: SKColor(red: 0.35, green: 0.57, blue: 0.50, alpha: 1)
        case .dusk: SKColor(red: 0.30, green: 0.23, blue: 0.36, alpha: 1)
        case .night: SKColor(red: 0.07, green: 0.10, blue: 0.20, alpha: 1)
        }
    }

    private func recursivelyName(_ node: SKNode, _ name: String) {
        node.name = name
        for child in node.children { recursivelyName(child, name) }
    }

    #if os(iOS)
    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let point = touches.first?.location(in: self) else { return }
        let names = nodes(at: point).compactMap(\.name)
        if names.contains(where: { $0.hasPrefix("companion") }) {
            onCompanionTapped?()
            return
        }
        if let zoneName = names.first(where: { $0.hasPrefix("zone:") }),
           let zone = DenZone(rawValue: String(zoneName.dropFirst(5))) {
            onZoneTapped?(zone)
        }
    }
    #endif
}
