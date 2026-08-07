import SpriteKit

protocol WorldMapAssetProviding {
    func worldBackdrop(in bounds: CGRect) -> SKNode
    func connection(
        from start: CGPoint,
        to end: CGPoint,
        style: RegionPathStyle,
        lockedAppearance: LockedPathAppearance,
        state: RegionConnectionState
    ) -> SKNode
    func regionMarker(_ definition: RegionDefinition, state: RegionMapState) -> SKNode
    func greatTreeDenLandmark() -> SKNode
}

protocol RegionalMapAssetProviding {
    func regionalBackdrop(in bounds: CGRect) -> SKNode
    func routeSegment(from start: CGPoint, to end: CGPoint, state: RouteNodeState) -> SKNode
    func routeNode(_ definition: RouteNodeDefinition, state: RouteNodeState) -> SKNode
}

protocol MapLandmarkAssetProviding {
    func sipoExpeditionMarker(name: String) -> SKNode
}

protocol MapAssetProviding: WorldMapAssetProviding, RegionalMapAssetProviding, MapLandmarkAssetProviding {}

struct PlaceholderMapArtFactory: MapAssetProviding {
    private let ink = SKColor(red: 0.16, green: 0.13, blue: 0.12, alpha: 1)
    private let parchment = SKColor(red: 0.76, green: 0.67, blue: 0.46, alpha: 1)
    private let grass = SKColor(red: 0.34, green: 0.48, blue: 0.25, alpha: 1)
    private let forest = SKColor(red: 0.17, green: 0.33, blue: 0.20, alpha: 1)
    private let snow = SKColor(red: 0.73, green: 0.84, blue: 0.84, alpha: 1)
    private let water = SKColor(red: 0.18, green: 0.40, blue: 0.50, alpha: 1)
    private let gold = SKColor(red: 0.91, green: 0.63, blue: 0.24, alpha: 1)

    func worldBackdrop(in bounds: CGRect) -> SKNode {
        let root = SKNode()
        root.addChild(rect(size: bounds.size, color: water, position: CGPoint(x: bounds.midX, y: bounds.midY)))

        let landPath = CGMutablePath()
        landPath.move(to: CGPoint(x: 125, y: -20))
        landPath.addCurve(
            to: CGPoint(x: 165, y: 360),
            control1: CGPoint(x: 150, y: 105),
            control2: CGPoint(x: 92, y: 235)
        )
        landPath.addCurve(
            to: CGPoint(x: 142, y: 690),
            control1: CGPoint(x: 230, y: 470),
            control2: CGPoint(x: 92, y: 565)
        )
        landPath.addCurve(
            to: CGPoint(x: 225, y: 1_230),
            control1: CGPoint(x: 205, y: 855),
            control2: CGPoint(x: 160, y: 1_080)
        )
        landPath.addLine(to: CGPoint(x: 940, y: 1_230))
        landPath.addLine(to: CGPoint(x: 940, y: -20))
        landPath.closeSubpath()
        let land = SKShapeNode(path: landPath)
        land.fillColor = parchment
        land.strokeColor = ink
        land.lineWidth = 10
        land.isAntialiased = false
        root.addChild(land)

        let snowfield = SKShapeNode(ellipseOf: CGSize(width: 420, height: 380))
        snowfield.fillColor = snow.withAlphaComponent(0.76)
        snowfield.strokeColor = .clear
        snowfield.position = CGPoint(x: 650, y: 690)
        snowfield.zRotation = -0.18
        root.addChild(snowfield)

        addRiver(to: root)
        addWesternSea(to: root)
        addForest(to: root)
        addMountains(to: root)
        addSouthernGeography(to: root)
        addHarbor(to: root)
        return root
    }

    func connection(
        from start: CGPoint,
        to end: CGPoint,
        style: RegionPathStyle,
        lockedAppearance: LockedPathAppearance,
        state: RegionConnectionState
    ) -> SKNode {
        let root = SKNode()
        let path = curvedPath(from: start, to: end, bend: bend(for: style))
        let road = SKShapeNode(path: path)
        road.strokeColor = connectionColor(style: style, state: state)
        road.lineWidth = style == .foggySeaRoute ? 5 : 9
        road.glowWidth = state == .available ? 1 : 0
        road.alpha = state == .available ? 1 : (state == .revealedFuture ? 0.78 : 0.45)
        road.isAntialiased = false
        root.addChild(road)

        if state != .available {
            let label = mapLabel(state == .revealedFuture ? "◇" : lockedSymbol(lockedAppearance), size: 22)
            label.position = midpoint(start, end)
            label.fontColor = state == .revealedFuture ? gold : ink.withAlphaComponent(0.75)
            root.addChild(label)
        }
        return root
    }

    func regionMarker(_ definition: RegionDefinition, state: RegionMapState) -> SKNode {
        let root = SKNode()
        let ring = SKShapeNode(rectOf: CGSize(width: 118, height: 70), cornerRadius: 8)
        ring.fillColor = markerColor(for: definition.biome).withAlphaComponent(state == .locked || state == .future || state == .inaccessible ? 0.68 : 0.94)
        ring.strokeColor = state == .active ? gold : ink
        ring.lineWidth = state == .active ? 7 : 4
        ring.isAntialiased = false
        root.addChild(ring)

        let icon = mapLabel(biomeSymbol(definition.biome), size: 26)
        icon.position = CGPoint(x: 0, y: 6)
        icon.fontColor = ink
        root.addChild(icon)

        let name = mapLabel(definition.name, size: 13)
        name.position = CGPoint(x: 0, y: -28)
        name.fontColor = ink
        root.addChild(name)

        let badgeText: String? = switch state {
        case .active: "⚑"
        case .completed: "✓"
        case .locked, .inaccessible: "▣"
        case .future: "◇"
        case .unlocked: nil
        }
        if let badgeText {
            let badge = mapLabel(badgeText, size: 21)
            badge.position = CGPoint(x: 48, y: 24)
            badge.fontColor = state == .completed ? .systemGreen : (state == .active ? gold : ink)
            root.addChild(badge)
        }
        return root
    }

    func greatTreeDenLandmark() -> SKNode {
        let root = SKNode()
        root.addChild(rect(size: CGSize(width: 28, height: 58), color: SKColor(red: 0.34, green: 0.18, blue: 0.10, alpha: 1), position: CGPoint(x: 0, y: -12)))
        for point in [CGPoint(x: -23, y: 18), CGPoint(x: 0, y: 34), CGPoint(x: 25, y: 18), CGPoint(x: 0, y: 12)] {
            root.addChild(rect(size: CGSize(width: 48, height: 38), color: forest, position: point))
        }
        let door = rect(size: CGSize(width: 12, height: 20), color: gold, position: CGPoint(x: 0, y: -23))
        root.addChild(door)
        let label = mapLabel("Great Tree Den", size: 14)
        label.position = CGPoint(x: 0, y: -55)
        label.fontColor = ink
        root.addChild(label)
        return root
    }

    func regionalBackdrop(in bounds: CGRect) -> SKNode {
        let root = SKNode()
        root.addChild(rect(size: bounds.size, color: snow, position: CGPoint(x: bounds.midX, y: bounds.midY)))

        let thawed = SKShapeNode(ellipseOf: CGSize(width: 430, height: 300))
        thawed.fillColor = parchment
        thawed.strokeColor = .clear
        thawed.position = CGPoint(x: 105, y: 125)
        thawed.zRotation = -0.18
        root.addChild(thawed)

        for point in [
            CGPoint(x: 68, y: 105), CGPoint(x: 120, y: 190), CGPoint(x: 245, y: 185),
            CGPoint(x: 315, y: 330), CGPoint(x: 470, y: 385), CGPoint(x: 540, y: 510),
            CGPoint(x: 650, y: 565), CGPoint(x: 545, y: 690), CGPoint(x: 635, y: 770)
        ] {
            root.addChild(pixelPine(position: point, snowy: point.y > 230))
        }

        for index in 0..<8 {
            let peak = mountain(size: CGFloat(85 + (index % 3) * 18))
            peak.position = CGPoint(x: CGFloat(index) * 105 - 10, y: 920 + CGFloat(index % 2) * 55)
            root.addChild(peak)
        }

        let gate = rect(size: CGSize(width: 86, height: 14), color: ink, position: CGPoint(x: 425, y: 1_025))
        root.addChild(gate)
        let future = mapLabel("◇ Northern road", size: 15)
        future.position = CGPoint(x: 425, y: 1_048)
        future.fontColor = ink.withAlphaComponent(0.7)
        root.addChild(future)
        return root
    }

    func routeSegment(from start: CGPoint, to end: CGPoint, state: RouteNodeState) -> SKNode {
        let root = SKNode()
        let shadow = SKShapeNode(path: curvedPath(from: start, to: end, bend: 0.13))
        shadow.strokeColor = ink.withAlphaComponent(0.48)
        shadow.lineWidth = 13
        shadow.isAntialiased = false
        root.addChild(shadow)

        let trail = SKShapeNode(path: curvedPath(from: start, to: end, bend: 0.13))
        trail.strokeColor = state == .locked ? SKColor(white: 0.52, alpha: 0.62) : (state == .active ? gold : SKColor(red: 0.84, green: 0.76, blue: 0.55, alpha: 1))
        trail.lineWidth = state == .active ? 9 : 7
        trail.isAntialiased = false
        root.addChild(trail)
        if state == .locked {
            let blocker = mapLabel("×", size: 24)
            blocker.position = midpoint(start, end)
            blocker.fontColor = ink
            root.addChild(blocker)
        }
        return root
    }

    func routeNode(_ definition: RouteNodeDefinition, state: RouteNodeState) -> SKNode {
        let root = SKNode()
        let marker = SKShapeNode(rectOf: CGSize(width: definition.adventureID == nil ? 70 : 92, height: 58), cornerRadius: 5)
        marker.fillColor = state == .locked ? SKColor(white: 0.52, alpha: 0.88) : (state == .active ? gold : parchment)
        marker.strokeColor = ink
        marker.lineWidth = state == .active ? 6 : 4
        marker.isAntialiased = false
        root.addChild(marker)

        let stateText: String = switch state {
        case .locked: "▣"
        case .available: "⚑"
        case .active: "★"
        case .complete: "✓"
        case .replayable: "↻"
        }
        let badge = mapLabel(stateText, size: 22)
        badge.position = CGPoint(x: 0, y: 4)
        badge.fontColor = ink
        root.addChild(badge)

        let name = mapLabel(definition.name, size: 13)
        name.position = CGPoint(x: 0, y: -37)
        name.fontColor = ink
        root.addChild(name)
        return root
    }

    func sipoExpeditionMarker(name: String) -> SKNode {
        let root = SKNode()
        root.addChild(rect(size: CGSize(width: 35, height: 20), color: SKColor(red: 0.57, green: 0.29, blue: 0.14, alpha: 1), position: CGPoint(x: 2, y: 0)))
        root.addChild(rect(size: CGSize(width: 22, height: 22), color: SKColor(red: 0.65, green: 0.34, blue: 0.17, alpha: 1), position: CGPoint(x: -15, y: 10)))
        root.addChild(rect(size: CGSize(width: 10, height: 15), color: ink, position: CGPoint(x: -23, y: 12)))
        root.addChild(rect(size: CGSize(width: 27, height: 5), color: .systemRed, position: CGPoint(x: -2, y: 1)))
        root.addChild(rect(size: CGSize(width: 18, height: 16), color: SKColor(red: 0.32, green: 0.27, blue: 0.14, alpha: 1), position: CGPoint(x: 13, y: 7)))
        let label = mapLabel(name, size: 12)
        label.position = CGPoint(x: 0, y: -23)
        label.fontColor = ink
        root.addChild(label)
        return root
    }

    private func addRiver(to root: SKNode) {
        let path = CGMutablePath()
        path.move(to: CGPoint(x: 410, y: 1_220))
        path.addCurve(to: CGPoint(x: 350, y: 640), control1: CGPoint(x: 515, y: 1_040), control2: CGPoint(x: 280, y: 850))
        path.addCurve(to: CGPoint(x: 145, y: 410), control1: CGPoint(x: 430, y: 525), control2: CGPoint(x: 255, y: 485))
        let river = SKShapeNode(path: path)
        river.strokeColor = water.withAlphaComponent(0.9)
        river.lineWidth = 16
        river.isAntialiased = false
        root.addChild(river)

        let bridge = rect(size: CGSize(width: 50, height: 17), color: SKColor(red: 0.38, green: 0.23, blue: 0.13, alpha: 1), position: CGPoint(x: 343, y: 648))
        bridge.zRotation = 0.18
        root.addChild(bridge)
    }

    private func addWesternSea(to root: SKNode) {
        for y in stride(from: CGFloat(70), through: CGFloat(1_120), by: CGFloat(90)) {
            let wave = mapLabel("≈  ≈", size: 21)
            wave.position = CGPoint(x: 55 + y.truncatingRemainder(dividingBy: 38), y: y)
            wave.fontColor = snow.withAlphaComponent(0.62)
            root.addChild(wave)
        }
        let ship = mapLabel("▰⌁", size: 25)
        ship.position = CGPoint(x: 35, y: 760)
        ship.fontColor = ink.withAlphaComponent(0.48)
        root.addChild(ship)
    }

    private func addForest(to root: SKNode) {
        let points = [
            CGPoint(x: 250, y: 470), CGPoint(x: 300, y: 520), CGPoint(x: 375, y: 570),
            CGPoint(x: 240, y: 620), CGPoint(x: 320, y: 690), CGPoint(x: 405, y: 730),
            CGPoint(x: 470, y: 560), CGPoint(x: 490, y: 655), CGPoint(x: 265, y: 790)
        ]
        for point in points { root.addChild(pixelPine(position: point, snowy: false)) }
    }

    private func addMountains(to root: SKNode) {
        for index in 0..<9 {
            let peak = mountain(size: CGFloat(85 + (index % 3) * 22))
            peak.position = CGPoint(x: CGFloat(index) * 92 + 130, y: 1_035 + CGFloat(index % 2) * 42)
            root.addChild(peak)
        }
        let gate = mapLabel("▥", size: 32)
        gate.position = CGPoint(x: 510, y: 1_020)
        gate.fontColor = ink
        root.addChild(gate)
    }

    private func addSouthernGeography(to root: SKNode) {
        for point in [CGPoint(x: 355, y: 155), CGPoint(x: 430, y: 205), CGPoint(x: 610, y: 150), CGPoint(x: 705, y: 225)] {
            let hill = SKShapeNode(ellipseOf: CGSize(width: 80, height: 38))
            hill.fillColor = grass.withAlphaComponent(0.7)
            hill.strokeColor = ink.withAlphaComponent(0.45)
            hill.lineWidth = 4
            hill.position = point
            root.addChild(hill)
        }
        let ruin = mapLabel("Π", size: 34)
        ruin.position = CGPoint(x: 410, y: 70)
        ruin.fontColor = ink.withAlphaComponent(0.5)
        root.addChild(ruin)
    }

    private func addHarbor(to root: SKNode) {
        for x in stride(from: CGFloat(70), through: CGFloat(150), by: CGFloat(20)) {
            root.addChild(rect(size: CGSize(width: 17, height: 9), color: ink.withAlphaComponent(0.7), position: CGPoint(x: x, y: 570)))
        }
        let lighthouse = mapLabel("▥", size: 30)
        lighthouse.position = CGPoint(x: 150, y: 305)
        lighthouse.fontColor = ink
        root.addChild(lighthouse)
    }

    private func pixelPine(position: CGPoint, snowy: Bool) -> SKNode {
        let root = SKNode()
        root.position = position
        root.addChild(rect(size: CGSize(width: 8, height: 30), color: ink, position: CGPoint(x: 0, y: -8)))
        for (width, y) in [(40.0, 0.0), (31.0, 13.0), (21.0, 25.0)] {
            let canopy = SKShapeNode(path: trianglePath(width: width, height: 31))
            canopy.fillColor = snowy ? forest.mixed(with: snow, ratio: 0.42) : forest
            canopy.strokeColor = ink
            canopy.lineWidth = 2
            canopy.position = CGPoint(x: 0, y: y)
            canopy.isAntialiased = false
            root.addChild(canopy)
        }
        return root
    }

    private func mountain(size: CGFloat) -> SKNode {
        let peak = SKShapeNode(path: trianglePath(width: size, height: size * 0.78))
        peak.fillColor = SKColor(red: 0.38, green: 0.40, blue: 0.40, alpha: 1)
        peak.strokeColor = ink
        peak.lineWidth = 4
        peak.isAntialiased = false
        let cap = SKShapeNode(path: trianglePath(width: size * 0.42, height: size * 0.30))
        cap.fillColor = snow
        cap.strokeColor = .clear
        cap.position = CGPoint(x: 0, y: size * 0.22)
        peak.addChild(cap)
        return peak
    }

    private func trianglePath(width: CGFloat, height: CGFloat) -> CGPath {
        let path = CGMutablePath()
        path.move(to: CGPoint(x: -width / 2, y: -height / 2))
        path.addLine(to: CGPoint(x: 0, y: height / 2))
        path.addLine(to: CGPoint(x: width / 2, y: -height / 2))
        path.closeSubpath()
        return path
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
            control1: CGPoint(x: start.x + dx * 0.32 + normal.dx * offset, y: start.y + dy * 0.32 + normal.dy * offset),
            control2: CGPoint(x: start.x + dx * 0.68 - normal.dx * offset * 0.45, y: start.y + dy * 0.68 - normal.dy * offset * 0.45)
        )
        return path
    }

    private func bend(for style: RegionPathStyle) -> CGFloat {
        switch style {
        case .forestRoad: 0.13
        case .meadowRoad: -0.10
        case .coastalTrail: 0.18
        case .snowTrail: -0.12
        case .mountainPass: 0.22
        case .brokenRoad: -0.18
        case .foggySeaRoute: 0.08
        }
    }

    private func connectionColor(style: RegionPathStyle, state: RegionConnectionState) -> SKColor {
        if style == .foggySeaRoute { return snow }
        if state == .revealedFuture { return gold }
        return state == .available ? SKColor(red: 0.40, green: 0.27, blue: 0.14, alpha: 1) : ink
    }

    private func lockedSymbol(_ appearance: LockedPathAppearance) -> String {
        switch appearance {
        case .faded: "· · ·"
        case .broken: "×"
        case .fog: "≈ ? ≈"
        case .lockedGate: "▣"
        case .incompleteBridge: "╳"
        case .cloudCover: "☁"
        case .unlitSignpost: "⚑"
        }
    }

    private func markerColor(for biome: RegionBiome) -> SKColor {
        switch biome {
        case .woodland: grass
        case .winter, .mountain: snow
        case .meadow: SKColor(red: 0.57, green: 0.62, blue: 0.30, alpha: 1)
        case .marsh: SKColor(red: 0.34, green: 0.46, blue: 0.35, alpha: 1)
        case .coast: SKColor(red: 0.72, green: 0.58, blue: 0.32, alpha: 1)
        case .jungle: SKColor(red: 0.20, green: 0.48, blue: 0.27, alpha: 1)
        case .desert: SKColor(red: 0.75, green: 0.56, blue: 0.28, alpha: 1)
        case .ruins: SKColor(white: 0.55, alpha: 1)
        case .ocean: water
        }
    }

    private func biomeSymbol(_ biome: RegionBiome) -> String {
        switch biome {
        case .woodland: "♣"
        case .winter: "❄"
        case .meadow: "✿"
        case .marsh: "≋"
        case .coast: "⌁"
        case .mountain: "▲"
        case .jungle: "♠"
        case .desert: "☀"
        case .ruins: "Π"
        case .ocean: "≈"
        }
    }

    private func midpoint(_ first: CGPoint, _ second: CGPoint) -> CGPoint {
        CGPoint(x: (first.x + second.x) / 2, y: (first.y + second.y) / 2)
    }

    private func rect(size: CGSize, color: SKColor, position: CGPoint = .zero) -> SKSpriteNode {
        let node = SKSpriteNode(color: color, size: size)
        node.position = CGPoint(x: position.x.rounded(), y: position.y.rounded())
        return node
    }

    private func mapLabel(_ text: String, size: CGFloat) -> SKLabelNode {
        let label = SKLabelNode(text: text)
        label.fontName = "Menlo-Bold"
        label.fontSize = size
        label.horizontalAlignmentMode = .center
        label.verticalAlignmentMode = .center
        return label
    }
}

private extension SKColor {
    func mixed(with other: SKColor, ratio: CGFloat) -> SKColor {
        var r1: CGFloat = 0, g1: CGFloat = 0, b1: CGFloat = 0, a1: CGFloat = 0
        var r2: CGFloat = 0, g2: CGFloat = 0, b2: CGFloat = 0, a2: CGFloat = 0
        getRed(&r1, green: &g1, blue: &b1, alpha: &a1)
        other.getRed(&r2, green: &g2, blue: &b2, alpha: &a2)
        let amount = min(1, max(0, ratio))
        return SKColor(
            red: r1 + (r2 - r1) * amount,
            green: g1 + (g2 - g1) * amount,
            blue: b1 + (b2 - b1) * amount,
            alpha: a1 + (a2 - a1) * amount
        )
    }
}
