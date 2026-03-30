import XCTest
@testable import BowArrowGame

final class BowArrowGameTests: XCTestCase {
    func testShootCreatesArrow() {
        let viewModel = GameViewModel()
        let size = CGSize(width: 390, height: 844)
        viewModel.setSize(size)
        viewModel.updateAim(with: CGPoint(x: 200, y: 400), in: size)
        viewModel.shoot(in: size)

        XCTAssertEqual(viewModel.arrows.count, 1)
    }

    func testPauseToggle() {
        let viewModel = GameViewModel()
        viewModel.togglePause()
        XCTAssertTrue(viewModel.isPaused)
        viewModel.togglePause()
        XCTAssertFalse(viewModel.isPaused)
    }

    func testBowPositionIsStable() {
        let viewModel = GameViewModel()
        let size = CGSize(width: 390, height: 844)
        let bow = viewModel.bowPosition(in: size)
        XCTAssertEqual(bow.x, 90)
        XCTAssertEqual(bow.y, size.height - 140)
    }
}
