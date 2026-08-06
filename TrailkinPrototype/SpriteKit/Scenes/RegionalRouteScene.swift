import SpriteKit

struct RegionalRouteSceneRenderState: Equatable {
    var nodeStates: [AdventureID: RouteNodeState]
    var markerPosition: NormalizedMapPoint
    var companionName: String
    var regionCompleted: Bool
    var northernRoadRevealed: Bool
    var reducedMotion: Bool

    static func make(from save: GameSaveSnapshot, reducedMotion: Bool) -> RegionalRouteSceneRenderState {
        RegionalRouteSceneRenderState(
            nodeStates: Dictionary(uniqueKeysWithValues: GameContent.adventures.map {
                ($0.id, RouteProgressService.nodeState(for: $0.id, in: save))
            }),
            markerPosition: RouteProgressService.expeditionMarkerPosition(in: save),
            companionName: save.playerCompanion.customName,
            regionCompleted: RegionProgressionService.isComplete(.winterwilds, in: save),
            northernRoadRevealed: RegionProgressionService.isComplete(.winterwilds, in: save),
            reducedMotion: reducedMotion
        )
    }
}

final class RegionalRouteScene: SKScene {
    var onAdventureTapped: ((AdventureID) -> Void)?

    private let definition: RouteMapDefinition
    private let art: any MapAssetProviding
    private let mapCamera = SKCameraNode()
    private var contentRoot = SKNode()
    private var renderState = RegionalRouteSceneRenderState(
        nodeStates: [:],
        markerPosition: GameContent.routeNode(.hearthwoodRoad).normalizedMapPosition,
        companionName: "Sipo",
        regionCompleted: false,
        northernRoadRevealed: false,
        reducedMotion: false
    )
    private var didBuild = false
    private var initialTouchInView: CGPoint?
    private var initialCameraPosition: CGPoint?
    private var touchMoved = false

    init(
        definition: RouteMapDefinition = GameContent.winterwildsRoute,
        art: any MapAssetProviding = PlaceholderMapArtFactory(),
        size: CGSize = CGSize(width: 390, height: 720)
    ) {
        self.definition = definition
        self.art = art
        super.init(size: size)
        scaleMode = .resizeFill
        anchorPoint = .zero
        backgroundColor = .black
        camera = mapCamera
        addChild(mapCamera)
        mapCamera.position = point(for: GameContent.routeNode(definition.entryNodeID).normalizedMapPosition)
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("RegionalRouteScene must be created with its route definition")
    }

    override func didMove(to view: SKView) {
        view.ignoresSiblingOrder = true
        #if os(iOS)
        view.isMultipleTouchEnabled = false
        #endif
        configureCameraScale()
        rebuild(markerStart: nil)
        didBuild = true
        recenterOnExpedition(animated: false)
    }

    override func didChangeSize(_ oldSize: CGSize) {
        configureCameraScale()
        constrainCamera()
    }

    func apply(_ state: RegionalRouteSceneRenderState) {
        guard state != renderState else { return }
        let previousPosition = didBuild ? contentRoot.childNode(withName: "//sipo-expedition")?.position : nil
        renderState = state
        if didBuild { rebuild(markerStart: previousPosition) }
    }

    func recenterOnExpedition(animated: Bool = true) {
        moveCamera(to: point(for: renderState.markerPosition), animated: animated)
    }

    private func rebuild(markerStart: CGPoint?) {
        contentRoot.removeFromParent()
        contentRoot = SKNode()
        addChild(contentRoot)

        let backdrop = art.regionalBackdrop(in: mapBounds)
        backdrop.zPosition = 0
        contentRoot.addChild(backdrop)

        for segment in definition.segments {
            let from = point(for: GameContent.routeNode(segment.fromNodeID).normalizedMapPosition)
            let to = point(for: GameContent.routeNode(segment.toNodeID).normalizedMapPosition)
            let state = renderState.nodeStates[segment.adventureID] ?? .locked
            let trail = art.routeSegment(from: from, to: to, state: state)
            trail.zPosition = 5
            contentRoot.addChild(trail)
        }

        for nodeID in definition.routeNodeIDs {
            let nodeDefinition = GameContent.routeNode(nodeID)
            let state = nodeDefinition.adventureID.flatMap { renderState.nodeStates[$0] }
                ?? (nodeID == definition.entryNodeID ? .complete : .locked)
            let marker = art.routeNode(nodeDefinition, state: state)
            marker.position = point(for: nodeDefinition.normalizedMapPosition)
            marker.zPosition = 20
            if let adventureID = nodeDefinition.adventureID {
                recursivelyName(marker, "adventure:\(adventureID.rawValue)")
            }
            contentRoot.addChild(marker)
            if state == .active && !renderState.reducedMotion {
                marker.run(.repeatForever(.sequence([
                    .scale(to: 1.06, duration: 0.65),
                    .scale(to: 1, duration: 0.65)
                ])), withKey: "active-node")
            }
        }

        addSummitPresentation()
        addSipoMarker(startingAt: markerStart)
        constrainCamera()
    }

    private func addSummitPresentation() {
        let completionPoint = point(for: GameContent.routeNode(definition.completionLandmarkID).normalizedMapPosition)
        if renderState.regionCompleted {
            let emblem = SKLabelNode(text: "✓ WINTERWILDS")
            emblem.fontName = "Menlo-Bold"
            emblem.fontSize = 18
            emblem.fontColor = .systemGreen
            emblem.position = CGPoint(x: completionPoint.x, y: completionPoint.y + 72)
            emblem.zPosition = 32
            contentRoot.addChild(emblem)
        }
        if renderState.northernRoadRevealed {
            let road = SKShapeNode(rectOf: CGSize(width: 9, height: 150))
            road.fillColor = SKColor(red: 0.91, green: 0.63, blue: 0.24, alpha: 0.82)
            road.strokeColor = .clear
            road.position = CGPoint(x: completionPoint.x - 12, y: completionPoint.y + 105)
            road.zRotation = -0.12
            road.zPosition = 6
            contentRoot.addChild(road)
            let future = SKLabelNode(text: "◇ Future northern journey")
            future.fontName = "Menlo-Bold"
            future.fontSize = 13
            future.fontColor = SKColor(white: 0.18, alpha: 0.82)
            future.position = CGPoint(x: completionPoint.x - 38, y: completionPoint.y + 165)
            future.zPosition = 32
            contentRoot.addChild(future)
        }
    }

    private func addSipoMarker(startingAt previous: CGPoint?) {
        let target = point(for: renderState.markerPosition)
        let marker = art.sipoExpeditionMarker(name: renderState.companionName)
        marker.name = "sipo-expedition"
        marker.zPosition = 50
        marker.position = previous ?? target
        contentRoot.addChild(marker)
        guard let previous, previous != target else { return }
        if renderState.reducedMotion {
            marker.position = target
            marker.alpha = 0.45
            marker.run(.fadeAlpha(to: 1, duration: 0.16), withKey: "marker-progress")
        } else {
            marker.run(.move(to: target, duration: 0.55), withKey: "marker-progress")
        }
    }

    private func focusAdventure(_ adventureID: AdventureID) {
        guard let marker = childNode(withName: "//adventure:\(adventureID.rawValue)") else { return }
        marker.removeAction(forKey: "selection-focus")
        let action: SKAction = renderState.reducedMotion
            ? .sequence([.fadeAlpha(to: 0.58, duration: 0.1), .fadeAlpha(to: 1, duration: 0.1)])
            : .sequence([.scale(to: 1.13, duration: 0.14), .scale(to: 1, duration: 0.18)])
        marker.run(action, withKey: "selection-focus")
    }

    private func moveCamera(to proposed: CGPoint, animated: Bool) {
        let target = constrainedCameraPosition(proposed)
        mapCamera.removeAction(forKey: "recenter")
        if animated && !renderState.reducedMotion {
            mapCamera.run(.move(to: target, duration: 0.32), withKey: "recenter")
        } else {
            mapCamera.position = target
        }
    }

    private func configureCameraScale() {
        guard size.width > 0 else { return }
        mapCamera.setScale(min(1.38, max(1.08, 465 / size.width)))
    }

    private var mapBounds: CGRect {
        CGRect(
            x: 0,
            y: 0,
            width: CGFloat(definition.contentBounds.width),
            height: CGFloat(definition.contentBounds.height)
        )
    }

    private func point(for normalized: NormalizedMapPoint) -> CGPoint {
        CGPoint(
            x: CGFloat(normalized.x * definition.contentBounds.width),
            y: CGFloat(normalized.y * definition.contentBounds.height)
        )
    }

    private func constrainCamera() {
        mapCamera.position = constrainedCameraPosition(mapCamera.position)
    }

    private func constrainedCameraPosition(_ proposed: CGPoint) -> CGPoint {
        let halfWidth = size.width * mapCamera.xScale / 2
        let halfHeight = size.height * mapCamera.yScale / 2
        let bounds = mapBounds
        let x: CGFloat = if halfWidth * 2 >= bounds.width {
            bounds.midX
        } else {
            min(bounds.maxX - halfWidth, max(bounds.minX + halfWidth, proposed.x))
        }
        let y: CGFloat = if halfHeight * 2 >= bounds.height {
            bounds.midY
        } else {
            min(bounds.maxY - halfHeight, max(bounds.minY + halfHeight, proposed.y))
        }
        return CGPoint(x: x, y: y)
    }

    private func recursivelyName(_ node: SKNode, _ name: String) {
        node.name = name
        for child in node.children { recursivelyName(child, name) }
    }

    #if os(iOS)
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first, let view else { return }
        initialTouchInView = touch.location(in: view)
        initialCameraPosition = mapCamera.position
        touchMoved = false
        mapCamera.removeAction(forKey: "recenter")
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first,
              let view,
              let start = initialTouchInView,
              let cameraStart = initialCameraPosition else { return }
        let current = touch.location(in: view)
        let dx = current.x - start.x
        let dy = current.y - start.y
        if hypot(dx, dy) > 7 { touchMoved = true }
        mapCamera.position = constrainedCameraPosition(CGPoint(
            x: cameraStart.x - dx * mapCamera.xScale,
            y: cameraStart.y + dy * mapCamera.yScale
        ))
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        defer {
            initialTouchInView = nil
            initialCameraPosition = nil
        }
        guard !touchMoved, let touch = touches.first else { return }
        let location = touch.location(in: self)
        let names = nodes(at: location).compactMap(\.name)
        guard let rawID = names.compactMap({ name -> String? in
            guard name.hasPrefix("adventure:") else { return nil }
            return String(name.dropFirst("adventure:".count))
        }).first,
        let adventureID = AdventureID(rawValue: rawID) else { return }
        focusAdventure(adventureID)
        onAdventureTapped?(adventureID)
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        initialTouchInView = nil
        initialCameraPosition = nil
    }
    #endif
}
