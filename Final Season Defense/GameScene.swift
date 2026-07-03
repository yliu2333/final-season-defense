//
//  GameScene.swift
//  Final Season Defense
//
//  Created by Yuliang Liu on 11/18/25.
//

import SpriteKit

struct PhysicsCategory {
    static let player: UInt32   = 0x1 << 0
    static let enemy: UInt32    = 0x1 << 1
    static let snowball: UInt32 = 0x1 << 2
}

private enum GameState {
    case playing
    case gameOver
}

class GameScene: SKScene, SKPhysicsContactDelegate {

    // MARK: - Nodes

    private var rocky: SKSpriteNode!

    // Background layers
    private var backgroundNode: SKSpriteNode!
    private var farSnowLayer: SKSpriteNode!
    private var nearSnowLayer: SKSpriteNode!

    private var scoreLabel: SKLabelNode!
    private var score: Int = 0 {
        didSet { scoreLabel.text = "Score: \(score)" }
    }

    // Rocky animation textures
    private var rockyIdleTexture: SKTexture!
    private var rockyThrowTextures: [SKTexture] = []
    private var rockyWinTexture: SKTexture!
    private var rockyLoseTexture: SKTexture!

    // Fire & enemy spawn timing
    private var lastFireTime: TimeInterval = 0
    private let fireCooldown: TimeInterval = 0.15

    private var lastEnemySpawnTime: TimeInterval = 0
    private let enemySpawnInterval: TimeInterval = 1.0

    // Track time for touches & spawns
    private var lastUpdateTime: TimeInterval = 0

    // Game state & win condition timing
    private var gameState: GameState = .playing

    // Survive for this duration to win
    private var elapsedTime: TimeInterval = 0
    private let gameDuration: TimeInterval = 15.0

    // MARK: - Scene lifecycle

    override func didMove(to view: SKView) {
        physicsWorld.gravity = .zero
        physicsWorld.contactDelegate = self

        setupBackground()
        setupRocky()
        setupHUD()
        setupAudio()
    }

    // MARK: - Setup

    private func setupBackground() {
        // Solid fallback color
        backgroundColor = SKColor(red: 0.05, green: 0.05, blue: 0.12, alpha: 1.0)

        // Main pixel-art background (library at bottom, field at top)
        // Make sure you have an image asset named "rush_rhees_pixel"
        let bgTexture = SKTexture(imageNamed: "rush_rhees_pixel")
        bgTexture.filteringMode = .nearest

        backgroundNode = SKSpriteNode(texture: bgTexture)
        backgroundNode.position = CGPoint(x: size.width / 2, y: size.height / 2)
        backgroundNode.zPosition = 0
        backgroundNode.size = self.size
        addChild(backgroundNode)

        // Parallax snow / cloud layers (simple translucent overlays moving at different speeds)

        // Far layer: very subtle
        farSnowLayer = SKSpriteNode(color: SKColor(white: 1.0, alpha: 0.08),
                                    size: CGSize(width: size.width, height: size.height))
        farSnowLayer.anchorPoint = CGPoint(x: 0.5, y: 0.5)
        farSnowLayer.position = CGPoint(x: size.width / 2, y: size.height / 2)
        farSnowLayer.zPosition = 1
        addChild(farSnowLayer)

        // Near layer: slightly stronger
        nearSnowLayer = SKSpriteNode(color: SKColor(white: 1.0, alpha: 0.12),
                                     size: CGSize(width: size.width, height: size.height))
        nearSnowLayer.anchorPoint = CGPoint(x: 0.5, y: 0.5)
        nearSnowLayer.position = CGPoint(x: size.width / 2, y: size.height / 2)
        nearSnowLayer.zPosition = 2
        addChild(nearSnowLayer)
    }

    private func setupRocky() {
        // Load textures and enforce nearest filtering for crisp pixels
        rockyIdleTexture = SKTexture(imageNamed: "rocky_idle_back")
        rockyIdleTexture.filteringMode = .nearest

        let throw1 = SKTexture(imageNamed: "rocky_throw_1")
        let throw2 = SKTexture(imageNamed: "rocky_throw_2")
        throw1.filteringMode = .nearest
        throw2.filteringMode = .nearest
        rockyThrowTextures = [throw1, throw2]

        // Win / lose pose textures
        rockyWinTexture = SKTexture(imageNamed: "rocky_win")
        rockyWinTexture.filteringMode = .nearest

        rockyLoseTexture = SKTexture(imageNamed: "rocky_lose")
        rockyLoseTexture.filteringMode = .nearest

        rocky = SKSpriteNode(texture: rockyIdleTexture)
        rocky.size = CGSize(width: 32, height: 32)
        // Place Rocky slightly lower on the left side of the library roof
        rocky.position = CGPoint(x: 50, y: 80)
        rocky.zPosition = 10

        rocky.physicsBody = SKPhysicsBody(circleOfRadius: 14)
        rocky.physicsBody?.isDynamic = false
        rocky.physicsBody?.categoryBitMask = PhysicsCategory.player
        rocky.physicsBody?.contactTestBitMask = PhysicsCategory.enemy
        rocky.physicsBody?.collisionBitMask = 0

        addChild(rocky)
    }

    private func setupHUD() {
        scoreLabel = SKLabelNode(fontNamed: "Menlo")
        scoreLabel.fontSize = 10
        scoreLabel.horizontalAlignmentMode = .left
        scoreLabel.verticalAlignmentMode = .top
        scoreLabel.position = CGPoint(x: 8, y: size.height - 8)
        scoreLabel.zPosition = 100
        scoreLabel.text = "Score: 0"
        addChild(scoreLabel)
    }

    private func setupAudio() {
        // Background music (ensure bgm.mp3 is in the bundle)
        if let bgmURL = Bundle.main.url(forResource: "bgm", withExtension: "mp3") {
            let bgmNode = SKAudioNode(url: bgmURL)
            bgmNode.autoplayLooped = true
            addChild(bgmNode)
        }
    }

    // MARK: - Enemy

    private func spawnEnemy(currentTime: TimeInterval) {
        if currentTime - lastEnemySpawnTime < enemySpawnInterval { return }
        lastEnemySpawnTime = currentTime

        let enemyTexture = SKTexture(imageNamed: "enemy_exam")
        enemyTexture.filteringMode = .nearest

        let enemy = SKSpriteNode(texture: enemyTexture)
        enemy.size = CGSize(width: 32, height: 32)
        enemy.name = "enemy"

        let minX: CGFloat = 32
        let maxX: CGFloat = size.width - 32
        let randomX = CGFloat.random(in: minX...maxX)

        enemy.position = CGPoint(x: randomX, y: size.height + 16)
        enemy.zPosition = 20

        enemy.physicsBody = SKPhysicsBody(circleOfRadius: 14)
        enemy.physicsBody?.isDynamic = true
        enemy.physicsBody?.categoryBitMask = PhysicsCategory.enemy
        enemy.physicsBody?.contactTestBitMask = PhysicsCategory.snowball | PhysicsCategory.player
        enemy.physicsBody?.collisionBitMask = 0

        addChild(enemy)

        // Give the enemy a downward velocity
        let speed: CGFloat = -40.0
        enemy.physicsBody?.velocity = CGVector(dx: 0, dy: speed)
    }

    // MARK: - Snowball

    private func fireSnowball(towards location: CGPoint, currentTime: TimeInterval) {
        if currentTime - lastFireTime < fireCooldown {
            return
        }
        lastFireTime = currentTime

        // Throw sound effect (ensure throw.wav is in the bundle)
        run(SKAction.playSoundFileNamed("throw", waitForCompletion: false))

        // Trigger Rocky's throw animation (texture sequence + action sequence)
        runRockyThrowAnimation()

        let snowballTexture = SKTexture(imageNamed: "snowball")
        snowballTexture.filteringMode = .nearest

        let snowball = SKSpriteNode(texture: snowballTexture)
        snowball.size = CGSize(width: 12, height: 12)
        snowball.position = CGPoint(x: rocky.position.x,
                                    y: rocky.position.y + 16)
        snowball.zPosition = 15
        snowball.name = "snowball"

        let body = SKPhysicsBody(circleOfRadius: 6)
        body.isDynamic = true
        body.categoryBitMask = PhysicsCategory.snowball
        body.contactTestBitMask = PhysicsCategory.enemy
        body.collisionBitMask = 0
        snowball.physicsBody = body

        addChild(snowball)

        // Compute direction from Rocky to touch location
        let dx = location.x - snowball.position.x
        let dy = location.y - snowball.position.y
        let length = sqrt(dx*dx + dy*dy)
        guard length > 0 else { return }

        let dirX = dx / length
        let dirY = dy / length

        let speed: CGFloat = 200.0
        let velocity = CGVector(dx: dirX * speed, dy: dirY * speed)
        snowball.physicsBody?.velocity = velocity

        // Auto-remove after some time
        let life: TimeInterval = 3.0
        snowball.run(.sequence([.wait(forDuration: life), .removeFromParent()]))
    }

    // Rocky throw animation: uses texture sequence + action sequence, keeping size consistent
    private func runRockyThrowAnimation() {
        // Remember current size (normally 32x32)
        let originalSize = rocky.size

        rocky.removeAction(forKey: "throwAnim")

        let animateThrow = SKAction.animate(with: rockyThrowTextures,
                                            timePerFrame: 0.08,
                                            resize: false,
                                            restore: false)
        let backToIdle = SKAction.run { [weak self] in
            guard let self = self else { return }
            self.rocky.texture = self.rockyIdleTexture
            self.rocky.size = originalSize
        }

        let seq = SKAction.sequence([animateThrow, backToIdle])
        rocky.run(seq, withKey: "throwAnim")
    }

    // Rocky win animation: special pose + bouncing
    private func runRockyWinAnimation() {
        let originalSize = rocky.size
        let originalPosition = rocky.position

        rocky.removeAllActions()
        rocky.texture = rockyWinTexture
        rocky.size = originalSize

        let jumpUp = SKAction.moveBy(x: 0, y: 8, duration: 0.12)
        let jumpDown = SKAction.moveBy(x: 0, y: -8, duration: 0.12)
        let scaleUp = SKAction.scale(to: 1.1, duration: 0.12)
        let scaleDown = SKAction.scale(to: 1.0, duration: 0.12)

        let moveSeq = SKAction.sequence([jumpUp, jumpDown])
        let scaleSeq = SKAction.sequence([scaleUp, scaleDown])
        let group = SKAction.group([moveSeq, scaleSeq])

        rocky.position = originalPosition
        rocky.run(SKAction.repeatForever(group), withKey: "rockyWin")
    }

    // Rocky lose animation: special pose + small shake
    private func runRockyLoseAnimation() {
        let originalSize = rocky.size
        let originalPosition = rocky.position

        rocky.removeAllActions()
        rocky.texture = rockyLoseTexture
        rocky.size = originalSize

        let tiltLeft = SKAction.rotate(toAngle: -.pi / 16, duration: 0.08)
        let tiltRight = SKAction.rotate(toAngle: .pi / 16, duration: 0.08)
        let center = SKAction.rotate(toAngle: 0, duration: 0.08)
        let shake = SKAction.sequence([tiltLeft, tiltRight, center])

        let drop = SKAction.moveBy(x: 0, y: -6, duration: 0.18)
        let settle = SKAction.moveBy(x: 0, y: 6, duration: 0.18)
        let moveSeq = SKAction.sequence([drop, settle])

        let group = SKAction.group([shake, moveSeq])

        rocky.position = originalPosition
        rocky.run(SKAction.repeatForever(group), withKey: "rockyLose")
    }

    // MARK: - Touches

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }

        // If the game has ended, tap to restart
        if gameState == .gameOver {
            let newScene = GameScene(size: self.size)
            newScene.scaleMode = self.scaleMode
            self.view?.presentScene(newScene,
                                    transition: SKTransition.fade(withDuration: 0.5))
            return
        }

        // Normal gameplay: fire a snowball
        let location = touch.location(in: self)
        fireSnowball(towards: location, currentTime: lastUpdateTime)
    }

    // MARK: - Physics contact

    func didBegin(_ contact: SKPhysicsContact) {
        let maskA = contact.bodyA.categoryBitMask
        let maskB = contact.bodyB.categoryBitMask
        let combo = maskA | maskB

        switch combo {
        case PhysicsCategory.snowball | PhysicsCategory.enemy:
            handleSnowballHitEnemy(contact: contact)
        case PhysicsCategory.player | PhysicsCategory.enemy:
            handleEnemyHitPlayer(contact: contact)
        default:
            break
        }
    }

    private func handleSnowballHitEnemy(contact: SKPhysicsContact) {
        let enemyNode: SKNode?
        let snowballNode: SKNode?

        if contact.bodyA.categoryBitMask == PhysicsCategory.enemy {
            enemyNode = contact.bodyA.node
            snowballNode = contact.bodyB.node
        } else {
            enemyNode = contact.bodyB.node
            snowballNode = contact.bodyA.node
        }

        snowballNode?.removeFromParent()

        guard let enemy = enemyNode else { return }

        score += 1

        // Hit sound effect (ensure hit.wav is in the bundle)
        run(SKAction.playSoundFileNamed("hit", waitForCompletion: false))

        // Enemy death animation: action sequence (scale + fade + remove)
        let scaleDown = SKAction.scale(to: 0.4, duration: 0.15)
        let fadeOut = SKAction.fadeOut(withDuration: 0.15)
        let group = SKAction.group([scaleDown, fadeOut])
        let remove = SKAction.removeFromParent()
        let deathSequence = SKAction.sequence([group, remove])

        enemy.run(deathSequence)
    }

    private func handleEnemyHitPlayer(contact: SKPhysicsContact) {
        triggerGameEnd(win: false)
    }

    // MARK: - Game end (win / lose)

    private func triggerGameEnd(win: Bool) {
        // Prevent multiple triggers
        if gameState != .playing { return }
        gameState = .gameOver

        // Stop enemies from moving further
        enumerateChildNodes(withName: "enemy") { node, _ in
            node.physicsBody?.velocity = .zero
        }

        // Play Rocky's special win/lose animation
        if win {
            runRockyWinAnimation()
        } else {
            runRockyLoseAnimation()
        }

        // University colors: blue background, yellow text
        let urBlue = SKColor(red: 0.0, green: 0.2, blue: 0.5, alpha: 0.9)
        let urYellow = SKColor(red: 1.0, green: 0.85, blue: 0.3, alpha: 1.0)

        // Background panel behind the text
        let panelSize = CGSize(width: size.width * 0.85, height: 60)
        let panel = SKShapeNode(rectOf: panelSize, cornerRadius: 6)
        panel.fillColor = urBlue
        panel.strokeColor = .clear
        panel.position = CGPoint(x: size.width / 2, y: size.height / 2)
        panel.zPosition = 190
        panel.alpha = 0.0
        addChild(panel)

        // Title label: You Win! / Game Over
        let title = SKLabelNode(fontNamed: "Menlo")
        title.text = win ? "You Win!" : "Game Over"
        title.fontSize = 18
        title.fontColor = urYellow
        title.horizontalAlignmentMode = .center
        title.verticalAlignmentMode = .center
        title.position = CGPoint(x: size.width / 2, y: size.height / 2 + 10)
        title.zPosition = 200
        title.alpha = 0.0

        // Subtitle: tap to restart
        let subtitle = SKLabelNode(fontNamed: "Menlo")
        subtitle.text = "Tap to play again"
        subtitle.fontSize = 10
        subtitle.fontColor = urYellow
        subtitle.horizontalAlignmentMode = .center
        subtitle.verticalAlignmentMode = .center
        subtitle.position = CGPoint(x: size.width / 2, y: size.height / 2 - 12)
        subtitle.zPosition = 200
        subtitle.alpha = 0.0

        addChild(title)
        addChild(subtitle)

        // Fade in panel and title
        let fadeInPanel = SKAction.fadeIn(withDuration: 0.2)
        panel.run(fadeInPanel)

        let fadeInTitle = SKAction.fadeIn(withDuration: 0.25)
        title.run(fadeInTitle)

        // Subtitle fades in then blinks (action sequence)
        let wait = SKAction.wait(forDuration: 0.25)
        let fadeInSub = SKAction.fadeIn(withDuration: 0.25)
        let blink = SKAction.sequence([
            SKAction.fadeAlpha(to: 0.3, duration: 0.5),
            SKAction.fadeAlpha(to: 1.0, duration: 0.5)
        ])
        subtitle.run(SKAction.sequence([wait, fadeInSub,
                                        SKAction.repeatForever(blink)]))
    }

    // MARK: - Update

    override func update(_ currentTime: TimeInterval) {
        if lastUpdateTime == 0 {
            lastUpdateTime = currentTime
        }
        let dt = currentTime - lastUpdateTime
        lastUpdateTime = currentTime

        // If game is over, stop updating gameplay
        if gameState != .playing {
            return
        }

        // Track survival time; reaching gameDuration means win
        elapsedTime += dt
        if elapsedTime >= gameDuration {
            triggerGameEnd(win: true)
            return
        }

        // Normal enemy spawn
        spawnEnemy(currentTime: currentTime)

        // Check enemies: remove off-screen and detect crossing the fail line
        // Fail only when enemies pass below the library building
        let failLineY: CGFloat = 40.0

        enumerateChildNodes(withName: "enemy") { node, _ in
            // Remove enemies that have fallen far below the screen
            if node.position.y < -40 {
                node.removeFromParent()
                return
            }

            // If an enemy reaches the fail line, player loses
            if node.position.y <= failLineY {
                self.triggerGameEnd(win: false)
            }
        }

        // Parallax scrolling for background snow layers
        let farSpeed: CGFloat = -5.0
        let nearSpeed: CGFloat = -10.0

        if let far = farSnowLayer {
            far.position.y += farSpeed * CGFloat(dt)
            if far.position.y <= -size.height / 2 {
                far.position.y += size.height
            }
        }

        if let near = nearSnowLayer {
            near.position.y += nearSpeed * CGFloat(dt)
            if near.position.y <= -size.height / 2 {
                near.position.y += size.height
            }
        }
    }
}
