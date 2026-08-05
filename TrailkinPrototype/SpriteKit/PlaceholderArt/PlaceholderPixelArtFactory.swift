import SpriteKit

protocol DenAssetProviding {
    func giantTree(size: CGSize) -> SKNode
    func object(_ id: DenObjectID, scale: CGFloat, night: Bool) -> SKNode
    func emptyZone(_ zone: DenZone, scale: CGFloat) -> SKNode
}

protocol CompanionAssetProviding {
    func sipo(scale: CGFloat, sleeping: Bool) -> SKNode
}

struct PlaceholderPixelArtFactory: DenAssetProviding, CompanionAssetProviding {
    private let barkDark = SKColor(red: 0.20, green: 0.11, blue: 0.07, alpha: 1)
    private let bark = SKColor(red: 0.37, green: 0.20, blue: 0.11, alpha: 1)
    private let barkLight = SKColor(red: 0.50, green: 0.29, blue: 0.15, alpha: 1)
    private let moss = SKColor(red: 0.25, green: 0.40, blue: 0.22, alpha: 1)
    private let cream = SKColor(red: 0.91, green: 0.80, blue: 0.57, alpha: 1)

    func giantTree(size: CGSize) -> SKNode {
        let node = SKNode()
        node.addChild(rect(size: CGSize(width: size.width * 0.78, height: size.height * 0.76), color: barkDark, position: CGPoint(x: size.width * 0.5, y: size.height * 0.48)))
        node.addChild(rect(size: CGSize(width: size.width * 0.61, height: size.height * 0.63), color: bark, position: CGPoint(x: size.width * 0.5, y: size.height * 0.44)))
        node.addChild(rect(size: CGSize(width: size.width * 0.46, height: size.height * 0.52), color: SKColor(red: 0.18, green: 0.15, blue: 0.10, alpha: 1), position: CGPoint(x: size.width * 0.5, y: size.height * 0.43)))
        for x in stride(from: CGFloat(-0.4), through: CGFloat(1.0), by: CGFloat(0.2)) {
            node.addChild(rect(size: CGSize(width: size.width * 0.25, height: size.height * 0.12), color: x.truncatingRemainder(dividingBy: 0.4) == 0 ? moss : SKColor(red: 0.16, green: 0.32, blue: 0.17, alpha: 1), position: CGPoint(x: size.width * x, y: size.height * 0.88)))
        }
        node.addChild(rect(size: CGSize(width: size.width * 0.66, height: size.height * 0.035), color: barkLight, position: CGPoint(x: size.width * 0.5, y: size.height * 0.19)))
        return node
    }

    func sipo(scale: CGFloat, sleeping: Bool) -> SKNode {
        let root = SKNode()
        let body = rect(size: CGSize(width: 62, height: sleeping ? 28 : 38), color: SKColor(red: 0.58, green: 0.31, blue: 0.16, alpha: 1), position: CGPoint(x: 0, y: 10))
        root.addChild(body)
        let head = rect(size: CGSize(width: 42, height: 38), color: SKColor(red: 0.63, green: 0.34, blue: 0.17, alpha: 1), position: CGPoint(x: sleeping ? 24 : -19, y: sleeping ? 2 : 34))
        root.addChild(head)
        root.addChild(rect(size: CGSize(width: 12, height: 27), color: barkDark, position: CGPoint(x: sleeping ? 12 : -34, y: sleeping ? 0 : 37)))
        root.addChild(rect(size: CGSize(width: 12, height: 27), color: barkDark, position: CGPoint(x: sleeping ? 34 : -5, y: sleeping ? 0 : 37)))
        root.addChild(rect(size: CGSize(width: 25, height: 16), color: SKColor(red: 0.30, green: 0.16, blue: 0.10, alpha: 1), position: CGPoint(x: sleeping ? 37 : -22, y: sleeping ? -2 : 25)))
        if !sleeping {
            let leftEye = rect(size: CGSize(width: 5, height: 6), color: .black, position: CGPoint(x: -29, y: 40))
            leftEye.name = "sipoEye"
            root.addChild(leftEye)
            let rightEye = rect(size: CGSize(width: 5, height: 6), color: .black, position: CGPoint(x: -13, y: 40))
            rightEye.name = "sipoEye"
            root.addChild(rightEye)
            root.addChild(rect(size: CGSize(width: 47, height: 7), color: SKColor(red: 0.70, green: 0.10, blue: 0.08, alpha: 1), position: CGPoint(x: -5, y: 20)))
            let tail = rect(size: CGSize(width: 30, height: 7), color: barkLight, position: CGPoint(x: 43, y: 19))
            tail.name = "sipoTail"
            tail.zRotation = 0.35
            root.addChild(tail)
            root.addChild(rect(size: CGSize(width: 27, height: 24), color: SKColor(red: 0.34, green: 0.28, blue: 0.14, alpha: 1), position: CGPoint(x: 24, y: 24)))
        } else {
            let label = SKLabelNode(text: "z")
            label.fontName = "Menlo-Bold"
            label.fontColor = cream
            label.fontSize = 17
            label.position = CGPoint(x: 39, y: 28)
            root.addChild(label)
        }
        root.setScale(scale)
        nameRecursively(root, name: "companion")
        root.childNode(withName: "//companionTail")?.name = "companionTail"
        return root
    }

    func object(_ id: DenObjectID, scale: CGFloat, night: Bool) -> SKNode {
        let root = SKNode()
        switch id {
        case .basicBed:
            root.addChild(rect(size: CGSize(width: 72, height: 34), color: SKColor(red: 0.38, green: 0.49, blue: 0.25, alpha: 1)))
            root.addChild(rect(size: CGSize(width: 55, height: 15), color: cream, position: CGPoint(x: -3, y: 7)))
        case .basicBowls:
            root.addChild(rect(size: CGSize(width: 28, height: 13), color: SKColor(red: 0.67, green: 0.36, blue: 0.18, alpha: 1), position: CGPoint(x: -17, y: 0)))
            root.addChild(rect(size: CGSize(width: 28, height: 13), color: SKColor(red: 0.35, green: 0.56, blue: 0.58, alpha: 1), position: CGPoint(x: 17, y: 0)))
        case .smallStorageChest:
            root.addChild(rect(size: CGSize(width: 62, height: 43), color: barkLight))
            root.addChild(rect(size: CGSize(width: 62, height: 7), color: barkDark, position: CGPoint(x: 0, y: 6)))
            root.addChild(rect(size: CGSize(width: 8, height: 11), color: cream, position: CGPoint(x: 0, y: 0)))
        case .simpleLantern:
            root.addChild(rect(size: CGSize(width: 30, height: 48), color: night ? SKColor(red: 1, green: 0.72, blue: 0.22, alpha: 1) : SKColor(red: 0.72, green: 0.45, blue: 0.16, alpha: 1)))
            root.addChild(rect(size: CGSize(width: 40, height: 7), color: barkDark, position: CGPoint(x: 0, y: -25)))
        case .basicRug:
            root.addChild(rect(size: CGSize(width: 100, height: 44), color: SKColor(red: 0.57, green: 0.18, blue: 0.13, alpha: 1)))
            root.addChild(rect(size: CGSize(width: 70, height: 12), color: cream))
        case .mossyWaterHole:
            root.addChild(rect(size: CGSize(width: 104, height: 53), color: moss))
            root.addChild(rect(size: CGSize(width: 82, height: 36), color: night ? SKColor(red: 0.18, green: 0.37, blue: 0.48, alpha: 1) : SKColor(red: 0.28, green: 0.65, blue: 0.68, alpha: 1)))
            for x: CGFloat in [-44, -18, 32, 47] { root.addChild(rect(size: CGSize(width: 17, height: 15), color: .gray, position: CGPoint(x: x, y: x.truncatingRemainder(dividingBy: 18)))) }
        case .woodenShelves:
            for y in [-24.0, 0, 24] { root.addChild(rect(size: CGSize(width: 78, height: 7), color: barkLight, position: CGPoint(x: 0, y: y))) }
            root.addChild(rect(size: CGSize(width: 7, height: 58), color: barkDark, position: CGPoint(x: -35, y: 0)))
            root.addChild(rect(size: CGSize(width: 7, height: 58), color: barkDark, position: CGPoint(x: 35, y: 0)))
        case .explorerWorkbench:
            root.addChild(rect(size: CGSize(width: 92, height: 13), color: barkLight, position: CGPoint(x: 0, y: 14)))
            root.addChild(rect(size: CGSize(width: 10, height: 46), color: barkDark, position: CGPoint(x: -35, y: -8)))
            root.addChild(rect(size: CGSize(width: 10, height: 46), color: barkDark, position: CGPoint(x: 35, y: -8)))
            root.addChild(rect(size: CGSize(width: 42, height: 27), color: SKColor(red: 0.77, green: 0.70, blue: 0.44, alpha: 1), position: CGPoint(x: 8, y: 21)))
        case .frostfireHearth:
            root.addChild(rect(size: CGSize(width: 82, height: 54), color: .darkGray))
            root.addChild(rect(size: CGSize(width: 45, height: 35), color: SKColor(red: 0.22, green: 0.72, blue: 0.89, alpha: 1), position: CGPoint(x: 0, y: 4)))
        }
        root.setScale(scale)
        return root
    }

    func emptyZone(_ zone: DenZone, scale: CGFloat) -> SKNode {
        let root = SKNode()
        let tile = SKShapeNode(rectOf: CGSize(width: 74, height: 46))
        tile.fillColor = SKColor(white: 0.7, alpha: 0.12)
        tile.strokeColor = SKColor(red: 0.91, green: 0.80, blue: 0.57, alpha: 0.6)
        tile.lineWidth = 3
        tile.isAntialiased = false
        root.addChild(tile)
        let plus = SKLabelNode(text: "+")
        plus.fontName = "Menlo-Bold"
        plus.fontSize = 24
        plus.fontColor = cream
        plus.verticalAlignmentMode = .center
        root.addChild(plus)
        root.setScale(scale)
        nameRecursively(root, name: "zone:\(zone.rawValue)")
        return root
    }

    func flower(color: SKColor = .yellow) -> SKNode {
        let root = SKNode()
        root.addChild(rect(size: CGSize(width: 4, height: 15), color: moss))
        for point in [CGPoint(x: -5, y: 9), CGPoint(x: 5, y: 9), CGPoint(x: 0, y: 14)] {
            root.addChild(rect(size: CGSize(width: 7, height: 7), color: color, position: point))
        }
        return root
    }

    func mushroom() -> SKNode {
        let root = SKNode()
        root.addChild(rect(size: CGSize(width: 7, height: 13), color: cream, position: CGPoint(x: 0, y: -5)))
        root.addChild(rect(size: CGSize(width: 22, height: 10), color: SKColor(red: 0.67, green: 0.18, blue: 0.12, alpha: 1), position: CGPoint(x: 0, y: 5)))
        return root
    }

    private func rect(size: CGSize, color: SKColor, position: CGPoint = .zero) -> SKSpriteNode {
        let node = SKSpriteNode(color: color, size: size)
        node.position = CGPoint(x: position.x.rounded(), y: position.y.rounded())
        node.texture?.filteringMode = .nearest
        return node
    }

    private func nameRecursively(_ node: SKNode, name: String) {
        if node.name == "sipoTail" { node.name = "companionTail" }
        else if node.name == "sipoEye" { node.name = "companionEye" }
        else { node.name = name }
        for child in node.children { nameRecursively(child, name: name) }
    }
}
