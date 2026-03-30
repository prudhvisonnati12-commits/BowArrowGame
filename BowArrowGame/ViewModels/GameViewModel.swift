import SwiftUI
import Combine

@MainActor
final class GameViewModel: ObservableObject {
    @Published private(set) var arrows: [Arrow] = []
    @Published private(set) var targets: [Target] = []
    @Published private(set) var hitEffects: [HitEffect] = []
    @Published private(set) var score: Int = 0
    @Published private(set) var player1Score: Int = 0
    @Published private(set) var player2Score: Int = 0
    @Published private(set) var currentPlayer: Int = 1
    @Published private(set) var timeRemaining: Int = 30
    @Published private(set) var isGameOver: Bool = false
    @Published private(set) var isPaused: Bool = false
    @Published private(set) var intermissionRemaining: Int = 0

    @Published var isAiming: Bool = false
    @Published var aimPoint: CGPoint = .zero

    private var timer: AnyCancellable?
    private var gameLoop: AnyCancellable?
    private var lastTick: CFTimeInterval = 0
    private let gravity: CGFloat = 700
    private let maxPower: CGFloat = 950
    private let minPower: CGFloat = 200
    private var lastSize: CGSize = .zero
    private let targetCount: Int = 3
    private let targetRadius: CGFloat = 22
    private let targetPadding: CGFloat = 10
    private let minTargetSpacing: CGFloat = 52
    private let intermissionSeconds: Int = 5

    func start() {
        _ = AudioManager.shared
        reset(clearTargets: true)
        startTimers()
    }

    func stop() {
        timer?.cancel()
        gameLoop?.cancel()
        isPaused = true
    }

    func setSize(_ size: CGSize) {
        if lastSize != size {
            lastSize = size
            if targets.isEmpty {
                spawnTargets(count: targetCount)
            }
        }
    }

    func togglePause() {
        if isGameOver {
            start()
            return
        }
        if intermissionRemaining > 0 { return }
        isPaused.toggle()
        // Reset tick so we don't get a large dt spike after pausing.
        lastTick = 0
    }

    func bowPosition(in size: CGSize) -> CGPoint {
        lastSize = size
        return CGPoint(x: 90, y: size.height - 140)
    }

    func updateAim(with location: CGPoint, in size: CGSize) {
        guard !isGameOver, !isPaused, intermissionRemaining == 0, arrows.isEmpty else {
            if isAiming {
                isAiming = false
            }
            return
        }
        isAiming = true
        let bow = bowPosition(in: size)
        let dx = location.x - bow.x
        let dy = location.y - bow.y
        let length = max(20, min(200, sqrt(dx * dx + dy * dy)))
        let angle = atan2(dy, dx)
        let point = CGPoint(x: bow.x + cos(angle) * length,
                            y: bow.y + sin(angle) * length)
        aimPoint = point
    }


    func shoot(in size: CGSize) {
        guard isAiming, !isGameOver, !isPaused, intermissionRemaining == 0 else { return }
        // Always end aiming on release, even if we can't shoot yet.
        isAiming = false
        guard arrows.isEmpty else { return }
        let bow = bowPosition(in: size)
        let dx = aimPoint.x - bow.x
        let dy = aimPoint.y - bow.y
        let distance = max(20, min(200, sqrt(dx * dx + dy * dy)))
        let angle = atan2(dy, dx)
        let power = minPower + (distance / 180) * (maxPower - minPower)

        let velocity = CGVector(dx: cos(angle) * power, dy: sin(angle) * power)
        let arrow = Arrow(position: bow, velocity: velocity)
        arrows.append(arrow)
    }

    private func startTimers() {
        timer?.cancel()
        gameLoop?.cancel()

        timer = Timer.publish(every: 1.0, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                self?.tickTimer()
            }

        gameLoop = Timer.publish(every: 1.0 / 60.0, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                self?.step()
            }
    }

    private func tickTimer() {
        guard !isGameOver else { return }
        if intermissionRemaining > 0 {
            intermissionRemaining -= 1
            if intermissionRemaining == 0 {
                isPaused = false
                currentPlayer = 2
                timeRemaining = 30
                arrows.removeAll()
                targets.removeAll()
                // Reset tick to avoid a large dt spike after intermission.
                lastTick = 0
                spawnTargets(count: targetCount)
            }
            return
        }
        guard !isPaused else { return }
        if intermissionRemaining > 0 {
            intermissionRemaining -= 1
            if intermissionRemaining == 0 {
                isPaused = false
                currentPlayer = 2
                timeRemaining = 30
                arrows.removeAll()
                targets.removeAll()
                spawnTargets(count: targetCount)
            }
            return
        }
        if timeRemaining > 0 {
            timeRemaining -= 1
        } else {
            if currentPlayer == 1 {
                isPaused = true
                intermissionRemaining = intermissionSeconds
                arrows.removeAll()
                targets.removeAll()
                // Reset tick at the start of intermission.
                lastTick = 0
            } else {
                isGameOver = true
            }
        }
    }

    private func step() {
        guard !isPaused, !isGameOver, intermissionRemaining == 0 else { return }
        let now = CACurrentMediaTime()
        let dt = lastTick == 0 ? 1.0 / 60.0 : now - lastTick
        lastTick = now

        updateArrows(dt: CGFloat(dt))
        updateTargets(dt: CGFloat(dt))
        detectHits()
        cleanupEffects(now: now)

        if targets.count < targetCount {
            spawnTargets(count: targetCount - targets.count)
        }
    }

    private func updateArrows(dt: CGFloat) {
        arrows = arrows.compactMap { arrow in
            var arrow = arrow
            arrow.life += dt
            arrow.velocity.dy += gravity * dt
            arrow.position.x += arrow.velocity.dx * dt
            arrow.position.y += arrow.velocity.dy * dt
            arrow.rotation = atan2(arrow.velocity.dy, arrow.velocity.dx)

            if arrow.position.x > lastSize.width + 200 || arrow.position.y > lastSize.height + 200 || arrow.position.x < -200 || arrow.position.y < -200 {
                return nil
            }
            return arrow
        }
    }

    private func updateTargets(dt: CGFloat) {
        let minX: CGFloat = targetRadius + targetPadding
        let maxX: CGFloat = max(minX + 60, lastSize.width - targetRadius - targetPadding)
        targets = targets.map { target in
            var target = target
            target.position.x += target.velocity.dx * dt
            if target.position.x < minX {
                target.position.x = minX
                target.velocity.dx *= -1
            } else if target.position.x > maxX {
                target.position.x = maxX
                target.velocity.dx *= -1
            }
            return target
        }

        // Resolve overlaps by gently separating targets and reversing direction
        for i in targets.indices {
            for j in targets.indices where j > i {
                let dx = targets[j].position.x - targets[i].position.x
                let dy = targets[j].position.y - targets[i].position.y
                let dist = hypot(dx, dy)
                if dist < minTargetSpacing {
                    let shift = (minTargetSpacing - dist) / 2
                    let direction: CGFloat = dx >= 0 ? 1 : -1
                    targets[i].position.x -= shift * direction
                    targets[j].position.x += shift * direction
                    targets[i].velocity.dx *= -1
                    targets[j].velocity.dx *= -1
                }
            }
        }
    }

    private func detectHits() {
        var remainingTargets: [Target] = []
        var remainingArrows: [Arrow] = arrows
        var hits = 0

        for target in targets {
            var hit = false
            for i in remainingArrows.indices {
                let arrow = remainingArrows[i]
                let dist = hypot(arrow.position.x - target.position.x, arrow.position.y - target.position.y)
                if dist < target.radius {
                    if currentPlayer == 1 { player1Score += 10 } else { player2Score += 10 }
                    score = player1Score + player2Score
                    hitEffects.append(HitEffect(position: target.position, startTime: CACurrentMediaTime()))
                    AudioManager.shared.playHit()
                    remainingArrows.remove(at: i)
                    hit = true
                    hits += 1
                    break
                }
            }
            if !hit { remainingTargets.append(target) }
        }

        targets = remainingTargets
        arrows = remainingArrows

        if hits > 0 {
            spawnTargets(count: hits)
        }
    }

    private func spawnTargets(count: Int) {
        guard lastSize != .zero else { return }
        let width = lastSize.width
        let height = lastSize.height
        let bow = bowPosition(in: lastSize)
        let safeRect = CGRect(x: 0, y: height - 360, width: 280, height: 360)
        let minY: CGFloat = 180
        let maxY: CGFloat = max(minY + 60, height - 260)

        var spawned = 0
        while spawned < count {
            let y = CGFloat(Int.random(in: Int(minY)...Int(maxY)))
            let x = CGFloat(Int.random(in: Int(targetRadius + targetPadding)...Int(max(targetRadius + targetPadding + 60, width - targetRadius - targetPadding))))
            let candidate = CGPoint(x: x, y: y)

            if safeRect.contains(candidate) { continue }
            if hypot(candidate.x - bow.x, candidate.y - bow.y) < 260 { continue }
            if targets.contains(where: { hypot($0.position.x - candidate.x, $0.position.y - candidate.y) < minTargetSpacing }) { continue }

            let speed = CGFloat(Int.random(in: 260...360))
            let direction: CGFloat = Bool.random() ? 1 : -1
            targets.append(Target(position: candidate,
                                  velocity: CGVector(dx: speed * direction, dy: 0),
                                  radius: targetRadius))
            spawned += 1
        }
    }

    private func reset(clearTargets: Bool) {
        arrows = []
        if clearTargets { targets = [] }
        hitEffects = []
        score = 0
        player1Score = 0
        player2Score = 0
        currentPlayer = 1
        timeRemaining = 30
        isGameOver = false
        isAiming = false
        aimPoint = .zero
        lastTick = 0
        isPaused = false
        intermissionRemaining = 0
    }
    private func cleanupEffects(now: CFTimeInterval) {
        hitEffects = hitEffects.filter { now - $0.startTime < 0.4 }
    }

    deinit {
        timer?.cancel()
        gameLoop?.cancel()
    }
}
