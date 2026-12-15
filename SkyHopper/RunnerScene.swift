import SpriteKit
import UIKit

final class RunnerScene: SKScene {
    var onCoinsChanged: ((Int) -> Void)?
    var onGameOver: ((Int) -> Void)?
    var onLevelChanged: ((Int) -> Void)?

    let audio = GameAudio()
    private let groundY: CGFloat = 70
    private let levelWidth: CGFloat = 3500
    private var currentLevel = 1
    private var levelDoor: SKSpriteNode?
    private var levelStartX: CGFloat{
        CGFloat(currentLevel - 1 ) * levelWidth
    }
    private var levelEndX: CGFloat{
        CGFloat(currentLevel) * levelWidth
    }
    private var doorX: CGFloat{
        levelEndX - 100
    }
    // Endless world: content spawns ahead of the camera and is removed once it scrolls off the left.
    private var nextGroundX: CGFloat = 0
    private var nextTreeX: CGFloat = 185
    private var treeCount = 0
    private var nextPlantX: CGFloat = 185
    private var nextEncounterX: CGFloat = 465
    private var encounterCount = 0
    private let startX: CGFloat = 110
    private let followCamera = SKCameraNode()
    private let leftButton = SKShapeNode(rectOf: CGSize(width: 66, height: 52), cornerRadius: 14)
    private let rightButton = SKShapeNode(rectOf: CGSize(width: 66, height: 52), cornerRadius: 14)
    private let jumpButton = SKShapeNode(rectOf: CGSize(width: 94, height: 52), cornerRadius: 14)
    private enum Direction { case left, right }

    private enum ObstacleKind: String, CaseIterable {
        case crate = "WoodCrate"
        case acorn = "EnemyAcorn"
        case spikes = "MetalSpikes"
        case beetle = "EnemyBeetle"

        var size: CGSize {
            switch self {
            case .crate: return CGSize(width: 38, height: 38)
            case .acorn: return CGSize(width: 40, height: 45)
            case .spikes: return CGSize(width: 48, height: 31)
            case .beetle: return CGSize(width: 50, height: 42)
            }
        }
    }

    private struct WorldTheme {
        let name: String
        let sky: String
        let ground: String
        let decoration: String
        let smallDecoration: String?
        let crate: String
        let groundEnemy: String
        let hazard: String
        let flyingEnemy: String
        let door: String?
    }

    private static let themes: [WorldTheme] = [
        WorldTheme(name: "Forest", sky: "ForestSky", ground: "ForestGround", decoration: "ForestTree", smallDecoration: nil, crate: "WoodCrate", groundEnemy: "EnemyAcorn", hazard: "MetalSpikes", flyingEnemy: "EnemyBeetle", door: nil),
        WorldTheme(name: "Castle", sky: "CastleSky", ground: "CastleGround", decoration: "CastlePillar", smallDecoration: "CastleTorch", crate: "CastleChest", groundEnemy: "EnemyKnight", hazard: "CastleSpikes", flyingEnemy: "EnemyGhost", door: "CastleDoor"),
        WorldTheme(name: "Beach", sky: "BeachSky", ground: "BeachGround", decoration: "BeachPalm", smallDecoration: "BeachShell", crate: "BeachCrate", groundEnemy: "EnemyCrab", hazard: "BeachUrchin", flyingEnemy: "EnemySeagull", door: "BeachDoor"),
        WorldTheme(name: "Deep Forest", sky: "DeepForestSky", ground: "DeepForestGround", decoration: "DeepForestTree", smallDecoration: "ForestMushroom", crate: "ForestLog", groundEnemy: "EnemySpider", hazard: "ForestThorns", flyingEnemy: "EnemyBat", door: "ForestMagicDoor"),
        WorldTheme(name: "Volcano", sky: "VolcanoSky", ground: "VolcanoGround", decoration: "VolcanoRock", smallDecoration: "VolcanoCrystal", crate: "MagmaCrate", groundEnemy: "EnemyFireSlime", hazard: "LavaSpikes", flyingEnemy: "EnemyFireSpirit", door: "VolcanoDoor"),
    ]
    static func environmentName(for level: Int) -> String {
        themes[(max(1, level) - 1) % themes.count].name
    }
    private var theme: WorldTheme { Self.themes[(currentLevel - 1) % Self.themes.count] }
    private var difficulty: Double { min(2.5, 1 + Double(currentLevel - 1) * 0.15) }
    private var spacing: CGFloat { max(200, 365 - CGFloat(currentLevel - 1) * 22) }
    private func textureName(for kind: ObstacleKind) -> String {
        switch kind {
        case .crate: return theme.crate
        case .acorn: return theme.groundEnemy
        case .spikes: return theme.hazard
        case .beetle: return theme.flyingEnemy
        }
    }
    private func selectKind(_ encounter: Int) -> ObstacleKind {
        let kinds = ObstacleKind.allCases
        if currentLevel == 1 && encounter < kinds.count { return kinds[encounter] }
        let pool: [ObstacleKind]
        switch currentLevel {
        case 1: pool = [.crate, .crate, .crate, .acorn, .beetle, .spikes]
        case 2: pool = [.crate, .crate, .acorn, .acorn, .beetle, .spikes]
        case 3: pool = [.crate, .acorn, .acorn, .beetle, .beetle, .spikes]
        case 4: pool = [.crate, .acorn, .beetle, .beetle, .spikes, .spikes]
        default: pool = [.crate, .acorn, .acorn, .beetle, .beetle, .spikes, .spikes, .spikes]
        }
        return pool.randomElement() ?? .crate
    }

    private struct Obstacle {
        let sprite: SKSpriteNode
        let kind: ObstacleKind
        var previousHitbox: CGRect

        var hitbox: CGRect { sprite.frame.insetBy(dx: 5, dy: 4) }
    }
    private var movementTouches: [ObjectIdentifier: Direction] = [:]
    private var heldKeys: Set<UIKeyboardHIDUsage> = []
    private let player = SKNode()
    private let costume = SKSpriteNode()
    private let runFrames = ["HeroIdle", "HeroRunA", "HeroRunB"].map { SKTexture(imageNamed: $0) }
    private let jumpFrame = SKTexture(imageNamed: "HeroJump")
    private let backdrop = SKSpriteNode(imageNamed: "ForestSky")
    private var obstacles: [Obstacle] = []
    private enum Loot: CaseIterable { case coin, bubble, helmet }
    private struct Drop {
        let node: SKNode
        let loot: Loot
    }

    private var drops: [Drop] = []
    private var bubble: SKNode?
    private var helmet: SKNode?
    private var damageCooldown: TimeInterval = 0
    private var damageContacts: Set<ObjectIdentifier> = []
    private var verticalSpeed: CGFloat = 0
    private var jumpsUsed = 0
    private var runTime: TimeInterval = 0
    private var lastUpdate: TimeInterval = 0
    private var idleTime: TimeInterval = 0
    private var collected = 0
    private var finished = false

    override func didMove(to view: SKView) {
        guard player.parent == nil else { return }
        camera = followCamera
        addChild(followCamera)
        backdrop.zPosition = -3
        followCamera.addChild(backdrop)

        costume.texture = runFrames[0]
        costume.size = CGSize(width: 51, height: 54)
        player.zPosition = 3
        player.addChild(costume)
        player.position = CGPoint(x: startX, y: groundY + 27)
        addChild(player)

        setUpControl(leftButton, title: "◀")
        setUpControl(rightButton, title: "▶")
        setUpControl(jumpButton, title: "Jump")
        layoutViewport()
        createLevelDoor()
        extendWorld()
        onLevelChanged?(currentLevel)
    }

    override func didChangeSize(_ oldSize: CGSize) {
        if player.parent != nil { layoutViewport() }
    }

    private func setUpControl(_ button: SKShapeNode, title: String) {
        button.fillColor = .black.withAlphaComponent(0.68)
        button.strokeColor = .white.withAlphaComponent(0.75)
        button.lineWidth = 2
        button.zPosition = 10
        let label = SKLabelNode(fontNamed: "AvenirNext-DemiBold")
        label.text = title
        label.fontSize = 21
        label.verticalAlignmentMode = .center
        label.zPosition = 1
        button.addChild(label)
        followCamera.addChild(button)
    }

    private func layoutViewport() {
        let textureSize = backdrop.texture?.size() ?? CGSize(width: 16, height: 9)
        let scale = max(size.width / textureSize.width, size.height / textureSize.height)
        backdrop.size = CGSize(width: textureSize.width * scale, height: textureSize.height * scale)
        let y = -size.height / 2 + 43
        leftButton.position = CGPoint(x: -size.width / 2 + 85, y: y)
        rightButton.position = CGPoint(x: leftButton.position.x + 76, y: y)
        jumpButton.position = CGPoint(x: size.width / 2 - 100, y: y)
        updateCamera()
    }

    private func updateCamera() {
        let halfWidth = size.width / 2
        // Only scroll forward, so the player can't walk back into ground that was cleaned up.
        let x = min(max(followCamera.position.x, player.position.x, levelStartX + halfWidth), max(levelStartX + halfWidth, levelEndX - halfWidth))
        let y = max(size.height / 2, player.position.y - size.height / 2 + 84)
        followCamera.position = CGPoint(x: x, y: y)
    }

    func resetInput() {
        lastUpdate = 0
        movementTouches.removeAll()
        heldKeys.removeAll()
        updateControlHighlights()
    }

    private var movingLeft: Bool {
        heldKeys.contains(.keyboardLeftArrow) || heldKeys.contains(.keyboardA) || movementTouches.values.contains(.left)
    }

    private var movingRight: Bool {
        heldKeys.contains(.keyboardRightArrow) || heldKeys.contains(.keyboardD) || movementTouches.values.contains(.right)
    }

    private func updateControlHighlights() {
        leftButton.alpha = movingLeft ? 1 : 0.78
        rightButton.alpha = movingRight ? 1 : 0.78
    }

    func handleKey(_ code: UIKeyboardHIDUsage, pressed: Bool) -> Bool {
        switch code {
        case .keyboardLeftArrow, .keyboardRightArrow, .keyboardA, .keyboardD, .keyboardSpacebar:
            if pressed {
                guard !finished, !isPaused else { return true }
                let firstPress = heldKeys.insert(code).inserted
                if code == .keyboardSpacebar && firstPress { jump() }
            } else {
                heldKeys.remove(code)
            }
            updateControlHighlights()
            return true
        default:
            return false
        }
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard !finished, !isPaused else { return }
        for touch in touches {
            let point = touch.location(in: followCamera)
            updateMovementTouch(touch)
            if jumpButton.contains(point) { jump() }
        }
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard !finished, !isPaused else { return }
        for touch in touches { updateMovementTouch(touch) }
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        for touch in touches { movementTouches.removeValue(forKey: ObjectIdentifier(touch)) }
        updateControlHighlights()
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        touchesEnded(touches, with: event)
    }

    private func updateMovementTouch(_ touch: UITouch) {
        let point = touch.location(in: followCamera)
        let id = ObjectIdentifier(touch)
        if leftButton.contains(point) {
            movementTouches[id] = .left
        } else if rightButton.contains(point) {
            movementTouches[id] = .right
        } else {
            movementTouches.removeValue(forKey: id)
        }
        updateControlHighlights()
    }

    private func jump() {
        guard !finished, !isPaused, jumpsUsed < 2 else { return }
        resetIdleAnimation()
        jumpsUsed += 1
        costume.texture = jumpFrame
        verticalSpeed = jumpsUsed == 1 ? 540 : 465
        audio.play("jump", rate: jumpsUsed == 1 ? 1 : 2)
        if jumpsUsed == 2 {
            let flip = SKAction.rotate(byAngle: -costume.xScale * .pi * 2, duration: 0.31)
            flip.timingMode = .easeInEaseOut
            costume.run(flip, withKey: "flip")
            scatterSparkles()
        }
    }

    private func scatterSparkles() {
        for index in 0..<8 {
            let radius: CGFloat = index.isMultiple(of: 2) ? 7 : 4
            let star = CGMutablePath()
            for point in 0..<8 {
                let angle = CGFloat(point) * .pi / 4
                let length = point.isMultiple(of: 2) ? radius : radius * 0.36
                let position = CGPoint(x: cos(angle) * length, y: sin(angle) * length)
                if point == 0 { star.move(to: position) } else { star.addLine(to: position) }
            }
            star.closeSubpath()
            let sparkle = SKShapeNode(path: star)
            sparkle.fillColor = index.isMultiple(of: 2) ? .white : .systemYellow
            sparkle.strokeColor = .clear
            sparkle.position = player.position
            sparkle.zPosition = 4
            sparkle.name = "transient"
            addChild(sparkle)
            let angle = CGFloat(index) * .pi / 4
            let drift = SKAction.moveBy(x: cos(angle) * 45 - 16, y: sin(angle) * 36, duration: 0.34)
            sparkle.run(.sequence([.group([drift, .fadeOut(withDuration: 0.34)]), .removeFromParent()]))
        }
    }
    
    private func createLevelDoor() {
        // Remove the previous level's door.
        levelDoor?.removeFromParent()

        let door = SKSpriteNode(
            color: SKColor(
                red: 0.40,
                green: 0.23,
                blue: 0.12,
                alpha: 1
            ),
            size: CGSize(width: 65, height: 105)
        )

        door.name = "levelDoor"
        door.position = CGPoint(
            x: doorX,
            y: groundY + 52.5
        )
        door.zPosition = 2

        if let image = theme.door {
            door.texture = SKTexture(imageNamed: image)
            door.colorBlendFactor = 0
        } else {
        // Door outline.
        let outline = SKShapeNode(
            rectOf: CGSize(width: 65, height: 105),
            cornerRadius: 7
        )
        outline.strokeColor = .systemYellow
        outline.lineWidth = 4
        outline.fillColor = .clear
        door.addChild(outline)

        // Door handle.
        let handle = SKShapeNode(circleOfRadius: 4)
        handle.fillColor = .systemYellow
        handle.strokeColor = .clear
        handle.position = CGPoint(x: 20, y: -5)
        door.addChild(handle)

        }

        // Level number above the door.
        let label = SKLabelNode(
            fontNamed: "AvenirNext-Bold"
        )
        label.text = "LEVEL \(currentLevel + 1)"
        label.fontSize = 17
        label.fontColor = .white
        label.position = CGPoint(x: 0, y: 68)
        door.addChild(label)

        addChild(door)
        levelDoor = door
    }
    
    
    private func checkLevelDoor() {
        guard !finished, levelDoor != nil else { return }
        if player.position.x >= doorX - 20 { enterNextLevel() }
    }

    private func enterNextLevel() {
        levelDoor?.removeFromParent()
        levelDoor = nil
        for obstacle in obstacles { obstacle.sprite.removeFromParent() }
        obstacles.removeAll()
        drops.forEach { $0.node.removeFromParent() }
        drops.removeAll()
        enumerateChildNodes(withName: "scenery") { node, _ in node.removeFromParent() }
        enumerateChildNodes(withName: "transient") { node, _ in node.removeFromParent() }
        currentLevel += 1
        damageContacts.removeAll()
        damageCooldown = 0
        player.position = CGPoint(x: levelStartX + startX, y: groundY + 27)
        verticalSpeed = 0
        jumpsUsed = 0
        runTime = 0
        resetIdleAnimation()
        costume.removeAction(forKey: "flip")
        costume.zRotation = 0
        costume.texture = runFrames[0]
        resetInput()
        followCamera.position = CGPoint(x: levelStartX + size.width / 2, y: size.height / 2)
        nextGroundX = levelStartX
        nextTreeX = levelStartX + 185
        nextPlantX = levelStartX + 185
        nextEncounterX = levelStartX + 465
        treeCount = 0
        encounterCount = 0
        backdrop.texture = SKTexture(imageNamed: theme.sky)
        layoutViewport()
        createLevelDoor()
        extendWorld()
        onLevelChanged?(currentLevel)
        audio.play("button")
    }

    private func extendWorld() {
        let spawnEdge = min(
            followCamera.position.x + size.width * 1.5,
            levelEndX
        )

        // Generate ground until the end of the level.
        while nextGroundX < spawnEdge {
            let tile = SKSpriteNode(imageNamed: theme.ground)

            tile.size = CGSize(
                width: 250.5,
                height: groundY
            )

            tile.position = CGPoint(
                x: nextGroundX + 125,
                y: groundY / 2
            )

            tile.zPosition = 1
            tile.name = "scenery"
            addChild(tile)

            nextGroundX += 250
        }

        // Generate trees.
        while nextTreeX < spawnEdge {
            let tree = SKSpriteNode(imageNamed: theme.decoration)

            let height: CGFloat =
                treeCount.isMultiple(of: 2) ? 135 : 102

            tree.size = CGSize(
                width: theme.name == "Forest" ? height * 1.1 : height * (tree.texture?.size().width ?? 1) / max(1, tree.texture?.size().height ?? 1),
                height: height
            )

            tree.position = CGPoint(
                x: nextTreeX,
                y: groundY + height / 2 - 8
            )

            tree.alpha = 0.74
            tree.zPosition = -2
            tree.name = "scenery"

            addChild(tree)

            treeCount += 1
            nextTreeX += 355
        }

        // Generate plants.
        while nextPlantX < spawnEdge {
            placePlant(at: nextPlantX)

            nextPlantX += CGFloat.random(in: 160...325)
        }

        // Generate enemies and coins.
        // Leave a clear area before the level door.
        let encounterLimit = min(
            spawnEdge,
            doorX - 170
        )

        while nextEncounterX < encounterLimit {
            placeEncounter(
                encounterCount,
                at: nextEncounterX
            )

            encounterCount += 1

            nextEncounterX += spacing + CGFloat.random(in: -15...15)
        }
    }


    private func removeOffscreen() {
        let cutoff = followCamera.position.x - size.width / 2 - 200
        enumerateChildNodes(withName: "scenery") { node, _ in
            if node.position.x < cutoff { node.removeFromParent() }
        }
        obstacles.removeAll { obstacle in
            guard obstacle.sprite.position.x < cutoff else { return false }
            obstacle.sprite.removeFromParent()
            return true
        }
        drops.removeAll { drop in
            guard drop.node.position.x < cutoff else { return false }
            drop.node.removeFromParent()
            return true
        }
    }

    private func placePlant(at x: CGFloat) {
        if let image = theme.smallDecoration {
            let prop = SKSpriteNode(imageNamed: image)
            let height: CGFloat = theme.name == "Castle" ? 48 : 25
            let textureSize = prop.texture?.size() ?? CGSize(width: 1, height: 1)
            prop.size = CGSize(width: height * textureSize.width / max(1, textureSize.height), height: height)
            prop.position = CGPoint(x: x, y: groundY + height / 2)
            prop.zPosition = -1
            prop.name = "scenery"
            addChild(prop)
            return
        }
        let plant = SKNode()
        plant.position = CGPoint(x: x, y: groundY - 2)
        plant.zPosition = -1
        plant.name = "scenery"
        plant.setScale(CGFloat.random(in: 0.78...1))
        for index in -1...1 {
            let direction = CGFloat(index)
            let path = CGMutablePath()
            path.move(to: .zero)
            path.addQuadCurve(to: CGPoint(x: direction * 10, y: 23 - abs(direction) * 5),
                              control: CGPoint(x: direction * 11, y: 7))
            path.addQuadCurve(to: .zero, control: CGPoint(x: direction * 3 + 4, y: 20))
            path.closeSubpath()
            let leaf = SKShapeNode(path: path)
            leaf.fillColor = index == 0 ? .systemGreen : SKColor(red: 0.3, green: 0.68, blue: 0.23, alpha: 1)
            leaf.strokeColor = SKColor(red: 0.11, green: 0.35, blue: 0.18, alpha: 1)
            plant.addChild(leaf)
        }
        let duration = Double.random(in: 1.1...1.8)
        let left = SKAction.rotate(toAngle: -0.12, duration: duration)
        let right = SKAction.rotate(toAngle: 0.12, duration: duration)
        left.timingMode = .easeInEaseOut
        right.timingMode = .easeInEaseOut
        plant.run(.sequence([.wait(forDuration: Double.random(in: 0...1.2)),
                             .repeatForever(.sequence([left, right]))]))
        addChild(plant)
    }

    private func placeEncounter(_ encounter: Int, at x: CGFloat) {
        let kind = selectKind(encounter)
        let sprite = SKSpriteNode(imageNamed: textureName(for: kind))
        sprite.size = kind.size
        sprite.position = CGPoint(x: x, y: groundY + sprite.size.height / 2 + (kind == .beetle ? 48 : 0))
        sprite.zPosition = 2
        switch kind {
        case .beetle:
            // Flying: big swoops from above its base height down to near the ground.
            // At the low point it hits a standing player, so time the run underneath.
            sprite.position.y += 36
            let dip = SKAction.moveBy(x: 0, y: -56, duration: 0.6 / difficulty)
            dip.timingMode = .easeInEaseOut
            sprite.run(.repeatForever(.sequence([dip, dip.reversed()])))
        case .acorn:
            // Ground: patrol left and right around its spawn point.
            // The texture faces right, so xScale = -1 while walking left.
            let reach: CGFloat = min(70 + CGFloat(currentLevel - 1) * 3, max(45, (spacing - 65) / 2))
            let walkTime = 0.9 / difficulty
            let faceLeft = SKAction.run { [weak sprite] in sprite?.xScale = -1 }
            let faceRight = SKAction.run { [weak sprite] in sprite?.xScale = 1 }
            let patrol = SKAction.sequence([
                faceLeft, .moveBy(x: -reach, y: 0, duration: walkTime),
                faceRight, .moveBy(x: reach * 2, y: 0, duration: walkTime * 2),
                faceLeft, .moveBy(x: -reach, y: 0, duration: walkTime)
            ])
            let waddle = SKAction.sequence([.rotate(toAngle: 0.1, duration: 0.15),
                                            .rotate(toAngle: -0.1, duration: 0.15)])
            sprite.run(.repeatForever(patrol))
            sprite.run(.repeatForever(waddle))
        default:
            break
        }
        addChild(sprite)
        obstacles.append(Obstacle(sprite: sprite, kind: kind, previousHitbox: sprite.frame.insetBy(dx: 5, dy: 4)))

        if encounter.isMultiple(of: 2) {
            addDrop(.coin, at: CGPoint(x: x + 28, y: groundY + 108))
        }
    }

    @discardableResult
    private func addDrop(_ loot: Loot, at position: CGPoint) -> SKNode {
        let node: SKNode
        switch loot {
        case .coin:
            let coin = SKSpriteNode(imageNamed: "StarCoin")
            coin.size = CGSize(width: 28, height: 28)
            node = coin
        case .bubble: node = makeBubble(radius: 13)
        case .helmet: node = makeHelmet()
        }
        node.position = position
        node.zPosition = 2.5
        addChild(node)
        drops.append(Drop(node: node, loot: loot))
        return node
    }

    private func makeBubble(radius: CGFloat) -> SKShapeNode {
        let node = SKShapeNode(circleOfRadius: radius)
        node.fillColor = SKColor.systemCyan.withAlphaComponent(0.12)
        node.strokeColor = .cyan
        node.lineWidth = 2
        let glint = SKShapeNode(ellipseOf: CGSize(width: radius * 0.55, height: radius * 0.23))
        glint.position = CGPoint(x: -radius * 0.39, y: radius * 0.61)
        glint.zRotation = 0.5
        glint.fillColor = .white
        glint.strokeColor = .clear
        node.addChild(glint)
        return node
    }

    private func makeHelmet() -> SKShapeNode {
        let outline = CGMutablePath()
        outline.move(to: CGPoint(x: -16, y: -5))
        outline.addQuadCurve(to: CGPoint(x: 16, y: -5), control: CGPoint(x: 0, y: 23))
        outline.closeSubpath()
        let node = SKShapeNode(path: outline)
        node.fillColor = SKColor(red: 0.56, green: 0.69, blue: 0.78, alpha: 1)
        node.strokeColor = SKColor(red: 0.16, green: 0.24, blue: 0.33, alpha: 1)
        node.lineWidth = 2
        let rim = SKShapeNode(rectOf: CGSize(width: 35, height: 5), cornerRadius: 2)
        rim.position.y = -5
        rim.fillColor = .lightGray
        rim.strokeColor = node.strokeColor
        node.addChild(rim)
        let gleam = SKShapeNode(ellipseOf: CGSize(width: 11, height: 3))
        gleam.fillColor = .white
        gleam.strokeColor = .clear
        gleam.position = CGPoint(x: -4, y: 5)
        node.addChild(gleam)
        for side in [-1.0, 1.0] as [CGFloat] {
            let horn = CGMutablePath()
            horn.move(to: CGPoint(x: side * 9, y: 2))
            horn.addQuadCurve(to: CGPoint(x: side * 18, y: 17),
                              control: CGPoint(x: side * 16, y: 6))
            horn.addQuadCurve(to: CGPoint(x: side * 15, y: 0),
                              control: CGPoint(x: side * 23, y: 6))
            horn.closeSubpath()
            let tip = SKShapeNode(path: horn)
            tip.fillColor = SKColor(red: 1, green: 0.91, blue: 0.69, alpha: 1)
            tip.strokeColor = node.strokeColor
            tip.lineWidth = 1.4
            node.addChild(tip)
        }
        node.setScale(1.1)
        return node
    }

    private func collect(_ drop: Drop) {
        switch drop.loot {
        case .coin:
            collected += 1
            burst(at: drop.node.position, gold: true)
            audio.play("coin")
            onCoinsChanged?(collected)
        case .bubble:
            if bubble == nil {
                let shield = makeBubble(radius: 34)
                shield.zPosition = 2
                player.addChild(shield)
                bubble = shield
            }
            audio.play("bubble_pickup")
        case .helmet:
            if helmet == nil {
                let hat = makeHelmet()
                hat.position = CGPoint(x: -1, y: 23)
                hat.zPosition = 1
                costume.addChild(hat)
                helmet = hat
            }
            audio.play("helmet_ding")
        }
        drop.node.removeFromParent()
    }

    private func absorbDamage() -> Bool {
        if let shield = bubble {
            bubble = nil
            shield.removeFromParent()
            burst(at: player.position, gold: false)
            audio.play("bubble_pop")
        } else if let hat = helmet {
            helmet = nil
            let point = costume.convert(hat.position, to: self)
            hat.removeFromParent()
            hat.position = point
            hat.zPosition = 5
            hat.name = "transient"
            addChild(hat)
            let direction = -costume.xScale
            let rise = SKAction.moveBy(x: direction * 16, y: 18, duration: 0.16)
            let fall = SKAction.moveBy(x: direction * 26, y: groundY - point.y - 18, duration: 0.34)
            rise.timingMode = .easeOut
            fall.timingMode = .easeIn
            hat.run(.sequence([
                .group([.sequence([rise, fall]), .rotate(byAngle: direction * 4, duration: 0.5)]),
                .fadeOut(withDuration: 0.18), .removeFromParent()
            ]))
            audio.play("helmet_break")
        } else {
            return false
        }
        damageCooldown = 0.6
        return true
    }

    private func burst(at position: CGPoint, gold: Bool) {
        let count = gold ? 13 : 8
        for index in 0..<count {
            let particle = SKShapeNode(circleOfRadius: gold ? CGFloat.random(in: 1.2...2.8) : CGFloat.random(in: 4...8))
            particle.fillColor = gold ? (index.isMultiple(of: 3) ? .white : .systemYellow) : .white
            particle.strokeColor = .clear
            particle.alpha = gold ? 1 : 0.78
            particle.zPosition = 4
            particle.position = position
            particle.name = "transient"
            addChild(particle)
            let angle = CGFloat(index) * 2 * .pi / CGFloat(count)
            let duration = Double.random(in: 0.24...0.43)
            let drift = SKAction.moveBy(x: cos(angle) * 28, y: sin(angle) * 19 + 9, duration: duration)
            drift.timingMode = .easeOut
            particle.run(.sequence([
                .group([drift, .fadeOut(withDuration: duration),
                        .scale(to: gold ? 0.15 : 2, duration: duration)]),
                .removeFromParent()
            ]))
        }
    }

    private func defeat(_ obstacle: Obstacle, fromBelow: Bool = false) {
        let position = obstacle.sprite.position
        let top = obstacle.hitbox.maxY
        obstacle.sprite.removeFromParent()
        burst(at: position, gold: false)
        audio.play(fromBelow ? "helmet_ding" : "poof")
        if !fromBelow {
            player.position.y = top + 22
            verticalSpeed = 325
            jumpsUsed = 1
            costume.removeAction(forKey: "flip")
            costume.zRotation = 0
            costume.texture = jumpFrame
        }

        if obstacle.kind == .acorn || obstacle.kind == .beetle {
            // Enemies pay out a coin right away, with a coin that floats up and fades.
            collected += 1
            if !fromBelow { audio.play("coin") }
            onCoinsChanged?(collected)
            let reward = SKSpriteNode(imageNamed: "StarCoin")
            reward.size = CGSize(width: 24, height: 24)
            reward.position = position
            reward.zPosition = 4
            reward.name = "transient"
            addChild(reward)
            let float = SKAction.moveBy(x: 0, y: 42, duration: 0.5)
            float.timingMode = .easeOut
            reward.run(.sequence([.group([float, .fadeOut(withDuration: 0.5)]), .removeFromParent()]))
        }

        if obstacle.kind == .crate {
            let direction = costume.xScale
            let item = addDrop(Loot.allCases.randomElement() ?? .coin, at: position)
            let rise = SKAction.moveBy(x: 22 * direction, y: 57, duration: 0.18)
            rise.timingMode = .easeOut
            let settle = SKAction.moveBy(x: 18 * direction, y: groundY + 19 - position.y - 57, duration: 0.31)
            settle.timingMode = .easeIn
            item.run(.sequence([rise, settle]), withKey: "emerge")
        }
    }

    private func resetIdleAnimation() {
        idleTime = 0
        costume.removeAction(forKey: "idle")
        costume.yScale = 1
    }

    private func updateIdle(dt: TimeInterval, moved: Bool) {
        if moved || jumpsUsed > 0 {
            resetIdleAnimation()
        } else {
            let wasStill = idleTime
            idleTime += dt
            if wasStill < 5 && idleTime >= 5 {
                let perkUp = SKAction.sequence([
                    .run { [weak self] in self?.audio.play("idle_greeting") },
                    .scaleY(to: 0.9, duration: 0.13), .scaleY(to: 1.13, duration: 0.18),
                    .scaleY(to: 0.96, duration: 0.12), .scaleY(to: 1, duration: 0.15)
                ])
                costume.run(.repeatForever(.sequence([perkUp, .wait(forDuration: 4.4)])), withKey: "idle")
            }
        }
    }

    private func beginGameOver() {
        finished = true
        resetInput()
        resetIdleAnimation()
        costume.removeAction(forKey: "flip")
        costume.zRotation = 0
        costume.texture = runFrames[0]
        audio.play("uh_oh")

        // Align the damaged display with the visor on the idle sprite.
        let screen = SKShapeNode(rectOf: CGSize(width: 21, height: 21), cornerRadius: 5)
        screen.position = CGPoint(x: 9, y: 5)
        screen.fillColor = SKColor(red: 0.08, green: 0.15, blue: 0.26, alpha: 1)
        screen.strokeColor = .cyan
        screen.zPosition = 1
        costume.addChild(screen)

        let path = CGMutablePath()
        path.addLines(between: [CGPoint(x: -5, y: 9), CGPoint(x: 1, y: 2),
                                CGPoint(x: -3, y: -2), CGPoint(x: 3, y: -9)])
        path.move(to: CGPoint(x: 1, y: 2))
        path.addLine(to: CGPoint(x: 9, y: 5))
        path.move(to: CGPoint(x: -3, y: -2))
        path.addLine(to: CGPoint(x: -9, y: -5))
        let crack = SKShapeNode(path: path)
        crack.strokeColor = .white
        crack.lineWidth = 1.35
        screen.addChild(crack)
        crack.run(.repeat(.sequence([.fadeAlpha(to: 0.2, duration: 0.04),
                                     .fadeIn(withDuration: 0.09)]), count: 7))

        let fall = SKAction.moveBy(x: -costume.xScale * 16, y: groundY + 16 - player.position.y, duration: 0.44)
        fall.timingMode = .easeIn
        let tip = SKAction.rotate(toAngle: -costume.xScale * .pi / 2, duration: 0.38)
        costume.run(.sequence([.wait(forDuration: 0.17), tip]))
        player.run(.sequence([
            .wait(forDuration: 0.18), .run { [weak self] in self?.audio.play("electric") },
            fall, .wait(forDuration: 0.42),
            .run { [weak self] in
                guard let self else { return }
                self.onGameOver?(self.collected)
            }
        ]))
    }

    override func update(_ currentTime: TimeInterval) {
        guard !finished else { return }
        if lastUpdate == 0 { lastUpdate = currentTime; return }
        let dt = min(currentTime - lastUpdate, 1.0 / 20.0)
        lastUpdate = currentTime
        let direction: CGFloat = (movingRight ? 1 : 0) - (movingLeft ? 1 : 0)
        let previousX = player.position.x
        let previousFeet = player.position.y - 22
        let previousHead = player.position.y + 41
        // No right edge anymore; the left edge is the side of the screen.
        let leftEdge = followCamera.position.x - size.width / 2 + 26
        player.position.x = max(previousX + direction * 240 * dt, leftEdge)
        let moved = player.position.x != previousX
        if direction != 0 { costume.xScale = direction }
        updateCamera()
        extendWorld()
        removeOffscreen()

        if jumpsUsed > 0 {
            verticalSpeed -= (bubble == nil ? 1350 : 1350 / 1.5) * dt
            player.position.y = max(groundY + 27, player.position.y + verticalSpeed * dt)
        }

        let hitbox = CGRect(x: player.position.x - 16, y: player.position.y - 22, width: 32, height: 42)
        damageCooldown = max(0, damageCooldown - dt)
        let overlapping: [ObjectIdentifier] = obstacles.compactMap { obstacle in
            hitbox.intersects(obstacle.hitbox) ? ObjectIdentifier(obstacle.sprite) : nil
        }
        damageContacts.formIntersection(overlapping)
        for index in obstacles.indices {
            let obstacle = obstacles[index]
            let target = obstacle.hitbox
            let startGap = previousFeet - obstacle.previousHitbox.maxY
            let endGap = hitbox.minY - target.maxY
            // Sweep through the top edge so a fast fall cannot pass through a target.
            if obstacle.kind != .spikes && verticalSpeed < 0 && startGap >= 0 && endGap <= 0 {
                let fraction = startGap == endGap ? 0 : startGap / (startGap - endGap)
                let contactX = previousX + (player.position.x - previousX) * fraction
                let targetX = obstacle.previousHitbox.minX +
                    (target.minX - obstacle.previousHitbox.minX) * fraction
                if contactX + 13 > targetX && contactX - 13 < targetX + target.width {
                    obstacles.remove(at: index)
                    defeat(obstacle)
                    break
                }
            }
            if helmet != nil && obstacle.kind == .beetle {
                // Check relative motion so a descending flyer can hit a stationary helmet.
                let helmetBox = CGRect(x: hitbox.minX, y: hitbox.maxY - 1, width: hitbox.width, height: 22)
                let startGap = obstacle.previousHitbox.minY - previousHead
                let endGap = target.minY - helmetBox.maxY
                var sweptHit = false
                if startGap >= 0 && endGap < 0 {
                    let fraction = startGap / (startGap - endGap)
                    let headX = previousX + (player.position.x - previousX) * fraction
                    let enemyX = obstacle.previousHitbox.minX +
                        (target.minX - obstacle.previousHitbox.minX) * fraction
                    sweptHit = headX + 16 > enemyX && headX - 16 < enemyX + target.width
                }
                if sweptHit || helmetBox.intersects(target) || hitbox.intersects(target) {
                    obstacles.remove(at: index)
                    defeat(obstacle, fromBelow: true)
                    break
                }
            }
            guard obstacle.kind != .crate, hitbox.intersects(target) else { continue }
            let contact = ObjectIdentifier(obstacle.sprite)
            guard damageContacts.insert(contact).inserted, damageCooldown == 0 else { continue }
            if !absorbDamage() {
                beginGameOver()
                return
            }
        }
        for index in obstacles.indices {
            let currentHitbox = obstacles[index].hitbox
            obstacles[index].previousHitbox = currentHitbox
        }

        if jumpsUsed > 0 && player.position.y <= groundY + 27 {
            verticalSpeed = 0
            jumpsUsed = 0
            costume.removeAction(forKey: "flip")
            costume.zRotation = 0
            audio.play("land")
        }
        if jumpsUsed == 0 {
            runTime = moved ? runTime + dt : 0
            costume.texture = runFrames[Int(runTime * 11) % runFrames.count]
        }
        updateIdle(dt: dt, moved: moved)

        let pickupBox = CGRect(x: player.position.x - 16, y: player.position.y - 22, width: 32, height: 42)
        let touched = drops.filter { drop in
            drop.node.action(forKey: "emerge") == nil &&
            pickupBox.intersects(drop.node.calculateAccumulatedFrame())
        }
        if !touched.isEmpty {
            let removed = Set(touched.map { ObjectIdentifier($0.node) })
            drops.removeAll { removed.contains(ObjectIdentifier($0.node)) }
            touched.forEach { collect($0) }
        }
        updateCamera()
        checkLevelDoor()
    }
}
