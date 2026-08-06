import SpriteKit

struct WorldMapSceneRenderState: Equatable {
    var regionStates: [RegionID: RegionMapState]
    var connectionStates: [String: RegionConnectionState]
    var activeRegionID: RegionID?
    var reducedMotion: Bool

    static func make(from save: GameSaveSnapshot, reducedMotion: Bool) -> WorldMapSceneRenderState {
        let regionStates = Dictionary(uniqueKeysWithValues: GameContent.worldMap.regionIDs.map {
            ($0, RegionProgressionService.state(for: $0, in: save))
        })
        let connectionStates = Dictionary(uniqueKeysWithValues: GameContent.regionConnections.map {
            ($0.id, RegionProgressionService.connectionState(for: $0, in: save))
        })
        let activeRegion = save.activeAdventureID.flatMap { activeAdventureID in
            GameContent.regions.first(where: { $0.adventureIDs.contains(activeAdventureID) })?.id
        }
        return WorldMapSceneRenderState(
            regionStates: regionStates,
            connectionStates: connectionStates,
            activeRegionID: activeRegion,
            reducedMotion: reducedMotion
        )
    }
}

final class WorldMapScene: SKScene {
    var onRegionTapped: ((RegionID) -> Void)?
    var onDenTapped: (() -> Void)?

    private let definition: WorldMapDefinition
    private let art: any MapAssetProviding
    private let mapCamera = SKCameraNode()
    private var contentRoot = SKNode()
    private var renderState = WorldMapSceneRenderState(
        regionStates: [:],
        connectionStates: [:],
        activeRegionID: .winterwilds,
        reducedMotion: false
    )
    private var didBuild = false
    private var initialTouchInView: CGPoint?
    private var initialCameraPosition: CGPoint?
    private var touchMoved = false

    init(
        definition: WorldMapDefinition = GameContent.worldMap,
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
        mapCamera.position = point(for: definition.initialCameraPosition)
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("WorldMapScene must be created with its data definition")
    }

    override func didMove(to view: SKView) {
        view.ignoresSiblingOrder = true
        #if os(iOS)
        view.isMultipleTouchEnabled = false
        #endif
        configureCameraScale()
        rebuild()
        didBuild = true
    }

    override func didChangeSize(_ oldSize: CGSize) {
        configureCameraScale()
        constrainCamera()
    }

    func apply(_ state: WorldMapSceneRenderState) {
        guard state != renderState else { return }
        renderState = state
        if didBuild { rebuild() }
    }

    func recenterOnDen(animated: Bool = true) {
        recenter(on: .hearthwood, animated: animated)
    }

    func recenterOnExpedition(animated: Bool = true) {
        recenter(on: renderState.activeRegionID ?? .winterwilds, animated: animated)
    }

    func recenter(on regionID: RegionID, animated: Bool = true) {
        let target = point(for: GameContent.region(regionID).normalizedMapPosition)
        moveCamera(to: target, animated: animated)
        focusMarker(regionID)
    }

    private func rebuild() {
        contentRoot.removeFromParent()
        contentRoot = SKNode()
        contentRoot.zPosition = 0
        addChild(contentRoot)

        let bounds = mapBounds
        let backdrop = art.worldBackdrop(in: bounds)
        backdrop.zPosition = 0
        contentRoot.addChild(backdrop)

        for connection in WorldMapValidator.validConnections(GameContent.regionConnections) {
            let start = point(for: GameContent.region(connection.fromRegionID).normalizedMapPosition)
            let end = point(for: GameContent.region(connection.toRegionID).normalizedMapPosition)
            let node = art.connection(
                from: start,
                to: end,
                style: connection.visualPathStyle,
                lockedAppearance: connection.lockedAppearance,
                state: renderState.connectionStates[connection.id] ?? .locked
            )
            node.zPosition = 5
            contentRoot.addChild(node)
        }

        for regionID in definition.regionIDs {
            let region = GameContent.region(regionID)
            let state = renderState.regionStates[regionID] ?? .future
            let marker = art.regionMarker(region, state: state)
            marker.position = point(for: region.normalizedMapPosition)
            marker.zPosition = 20
            recursivelyName(marker, "region:\(regionID.rawValue)")
            contentRoot.addChild(marker)
            applyAmbientAnimation(to: marker, state: state)
        }

        let den = art.greatTreeDenLandmark()
        let hearthwoodPoint = point(for: GameContent.hearthwood.normalizedMapPosition)
        den.position = CGPoint(x: hearthwoodPoint.x - 34, y: hearthwoodPoint.y + 84)
        den.zPosition = 30
        recursivelyName(den, "great-tree-den")
        contentRoot.addChild(den)
        constrainCamera()
    }

    private func applyAmbientAnimation(to marker: SKNode, state: RegionMapState) {
        guard !renderState.reducedMotion else { return }
        if state == .active {
            marker.run(.repeatForever(.sequence([
                .scale(to: 1.05, duration: 0.7),
                .scale(to: 1.0, duration: 0.7)
            ])), withKey: "active-pulse")
        }
    }

    private func focusMarker(_ regionID: RegionID) {
        guard let marker = childNode(withName: "//region:\(regionID.rawValue)") else { return }
        marker.removeAction(forKey: "selection-focus")
        let action: SKAction = renderState.reducedMotion
            ? .sequence([.fadeAlpha(to: 0.58, duration: 0.1), .fadeAlpha(to: 1, duration: 0.1)])
            : .sequence([.scale(to: 1.12, duration: 0.14), .scale(to: 1, duration: 0.18)])
        marker.run(action, withKey: "selection-focus")
    }

    private func moveCamera(to proposed: CGPoint, animated: Bool) {
        let target = constrainedCameraPosition(proposed)
        mapCamera.removeAction(forKey: "recenter")
        if animated && !renderState.reducedMotion {
            mapCamera.run(.move(to: target, duration: 0.34), withKey: "recenter")
        } else {
            mapCamera.position = target
        }
    }

    private func configureCameraScale() {
        guard size.width > 0 else { return }
        let scale = min(1.62, max(1.28, 585 / size.width))
        mapCamera.setScale(scale)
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
        if names.contains("great-tree-den") {
            onDenTapped?()
            return
        }
        guard let rawID = names.compactMap({ name -> String? in
            guard name.hasPrefix("region:") else { return nil }
            return String(name.dropFirst("region:".count))
        }).first,
        let regionID = RegionID(rawValue: rawID) else { return }
        focusMarker(regionID)
        onRegionTapped?(regionID)
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        initialTouchInView = nil
        initialCameraPosition = nil
    }
    #endif
}
