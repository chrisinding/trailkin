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
    private let hitAreas: [RegionHitAreaDefinition]
    private let art: any MapAssetProviding
    private let showsDebugHitAreas: Bool
    private let mapCamera = SKCameraNode()
    private var contentRoot = SKNode()
    private var renderState = WorldMapSceneRenderState(
        regionStates: [:],
        connectionStates: [:],
        activeRegionID: .winterwilds,
        reducedMotion: false
    )
    private var didBuild = false
    private(set) var selectedRegionID: RegionID?
    private var initialTouchInView: CGPoint?
    private var initialCameraPosition: CGPoint?
    private var touchMoved = false

    init(
        definition: WorldMapDefinition = GameContent.worldMap,
        hitAreas: [RegionHitAreaDefinition] = GameContent.worldMapHitAreas,
        art: any MapAssetProviding = MapArtProviderFactory.configured(),
        showsDebugHitAreas: Bool = ProcessInfo.processInfo.arguments.contains("-ShowMapHitAreas"),
        size: CGSize = CGSize(width: 390, height: 720)
    ) {
        self.definition = definition
        self.hitAreas = hitAreas
        self.art = art
        self.showsDebugHitAreas = showsDebugHitAreas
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
        let anchor = hitAreas.first(where: { $0.regionID == regionID })?.selectionAnchor
            ?? GameContent.region(regionID).normalizedMapPosition
        let target = point(for: anchor)
        moveCamera(to: target, animated: animated)
        setSelectedRegion(regionID)
    }

    func region(at scenePoint: CGPoint) -> RegionID? {
        guard mapBounds.contains(scenePoint) else { return nil }
        return RegionHitAreaResolver.region(
            at: NormalizedMapPoint(
                x: Double(scenePoint.x / mapBounds.width),
                y: Double(scenePoint.y / mapBounds.height)
            ),
            in: hitAreas
        )
    }

    @discardableResult
    func selectRegion(at scenePoint: CGPoint) -> RegionID? {
        guard let regionID = region(at: scenePoint) else { return nil }
        setSelectedRegion(regionID)
        onRegionTapped?(regionID)
        return regionID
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

        if let selectedRegionID,
           let selectedArea = hitAreas.first(where: { $0.regionID == selectedRegionID }) {
            addSelectionHighlight(for: selectedArea)
        }

        for hitArea in hitAreas {
            let regionID = hitArea.regionID
            let region = GameContent.region(regionID)
            let state = renderState.regionStates[regionID] ?? .future
            let marker = art.regionMarker(region, state: state)
            marker.position = point(for: hitArea.labelAnchor)
            marker.zPosition = 20
            recursivelyName(marker, "region:\(regionID.rawValue)")
            contentRoot.addChild(marker)
            applyAmbientAnimation(to: marker, state: state)
        }

        let den = art.greatTreeDenLandmark()
        den.position = point(for: GameContent.greatTreeDenMapAnchor)
        den.zPosition = 30
        recursivelyName(den, "great-tree-den")
        contentRoot.addChild(den)

        #if DEBUG
        if showsDebugHitAreas { addDebugHitAreaBoundaries() }
        #endif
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

    private func setSelectedRegion(_ regionID: RegionID) {
        selectedRegionID = regionID
        if didBuild { rebuild() }
        focusMarker(regionID)
    }

    private func addSelectionHighlight(for hitArea: RegionHitAreaDefinition) {
        let highlight = SKShapeNode(path: polygonPath(for: hitArea))
        highlight.name = "selected-region-highlight"
        highlight.fillColor = highlightColor(for: hitArea.regionID).withAlphaComponent(0.10)
        highlight.strokeColor = highlightColor(for: hitArea.regionID).withAlphaComponent(0.72)
        highlight.lineWidth = 5
        highlight.glowWidth = 4
        highlight.zPosition = 12
        contentRoot.addChild(highlight)

        guard !renderState.reducedMotion else { return }
        highlight.run(.repeatForever(.sequence([
            .fadeAlpha(to: 0.58, duration: 0.9),
            .fadeAlpha(to: 1.0, duration: 0.9)
        ])), withKey: "selection-breathe")

        let anchor = point(for: hitArea.selectionAnchor)
        let atmosphere = selectionAtmosphere(for: hitArea.regionID, around: anchor)
        atmosphere.zPosition = 16
        contentRoot.addChild(atmosphere)
    }

    private func selectionAtmosphere(for regionID: RegionID, around anchor: CGPoint) -> SKNode {
        let root = SKNode()
        let color = highlightColor(for: regionID)
        for index in 0..<8 {
            let mote = SKShapeNode(circleOfRadius: regionID == .winterwilds ? 2.4 : 2.0)
            mote.fillColor = color.withAlphaComponent(0.72)
            mote.strokeColor = .clear
            mote.position = CGPoint(
                x: anchor.x + CGFloat((index * 31) % 104) - 52,
                y: anchor.y + CGFloat((index * 47) % 80) - 40
            )
            let drift = SKAction.moveBy(
                x: regionID == .ambercoast || regionID == .westernHarbor ? 18 : 7,
                y: regionID == .winterwilds ? -24 : 24,
                duration: 1.6 + Double(index % 3) * 0.35
            )
            mote.run(.repeatForever(.sequence([drift, drift.reversed()])), withKey: "ambient-drift")
            root.addChild(mote)
        }
        return root
    }

    private func highlightColor(for regionID: RegionID) -> SKColor {
        switch regionID {
        case .winterwilds, .northernPass:
            SKColor(red: 0.75, green: 0.92, blue: 0.98, alpha: 1)
        case .ambercoast, .westernHarbor:
            SKColor(red: 0.98, green: 0.72, blue: 0.31, alpha: 1)
        case .greenwayCrossing:
            SKColor(red: 0.89, green: 0.86, blue: 0.38, alpha: 1)
        default:
            SKColor(red: 0.72, green: 0.91, blue: 0.48, alpha: 1)
        }
    }

    private func polygonPath(for hitArea: RegionHitAreaDefinition) -> CGPath {
        let path = CGMutablePath()
        guard let first = hitArea.normalizedPolygonPoints.first else { return path }
        path.move(to: point(for: first))
        for vertex in hitArea.normalizedPolygonPoints.dropFirst() {
            path.addLine(to: point(for: vertex))
        }
        path.closeSubpath()
        return path
    }

    #if DEBUG
    private func addDebugHitAreaBoundaries() {
        for hitArea in hitAreas {
            let boundary = SKShapeNode(path: polygonPath(for: hitArea))
            boundary.fillColor = .clear
            boundary.strokeColor = .systemPink
            boundary.lineWidth = 3
            boundary.zPosition = 90
            let name = SKLabelNode(text: hitArea.regionID.rawValue)
            name.fontName = "Menlo-Bold"
            name.fontSize = 11
            name.fontColor = .systemPink
            name.position = point(for: hitArea.accessibilityAnchor)
            name.zPosition = 91
            contentRoot.addChild(boundary)
            contentRoot.addChild(name)
        }
    }
    #endif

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
        if let rawID = names.compactMap({ name -> String? in
            guard name.hasPrefix("region:") else { return nil }
            return String(name.dropFirst("region:".count))
        }).first,
        let regionID = RegionID(rawValue: rawID) {
            setSelectedRegion(regionID)
            onRegionTapped?(regionID)
            return
        }
        _ = selectRegion(at: location)
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        initialTouchInView = nil
        initialCameraPosition = nil
    }
    #endif
}
