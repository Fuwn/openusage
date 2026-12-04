import XCTest
@testable import OpenUsage

final class SVGPathParserTests: XCTestCase {
    func testEveryBundledProviderMarkParsesToANonEmptyPath() throws {
        let marks = try XCTUnwrap(Bundle.openUsageResources.urls(forResourcesWithExtension: "svg", subdirectory: "ProviderIcons"))

        XCTAssertFalse(marks.isEmpty)

        for mark in marks {
            let markup = try String(contentsOf: mark, encoding: .utf8)
            let shapes = try XCTUnwrap(SVGPathParser.shapes(inMarkup: markup), "\(mark.lastPathComponent) uses an SVG command the parser does not read")

            XCTAssertFalse(shapes.isEmpty, "\(mark.lastPathComponent) has no path")

            for shape in shapes {
                XCTAssertFalse(shape.path.boundingBoxOfPath.isEmpty, "\(mark.lastPathComponent) has an empty path")
            }
        }
    }

    func testACommandTheParserDoesNotReadFailsTheWholeMark() {
        XCTAssertNil(SVGPathParser.shapes(inMarkup: #"<svg><path d="M0 0 A5 5 0 0 1 10 10Z"/></svg>"#))
    }

    func testCompactNumbersAndRelativeAndAbsoluteLinesDrawTheirGeometry() throws {
        let compact = try XCTUnwrap(SVGPathParser.shapes(inMarkup: #"<svg><path d="M.5.5l1-1h2v2z"/></svg>"#))
        let square = try XCTUnwrap(SVGPathParser.shapes(inMarkup: #"<svg><path d="M0 0h10v10H0z"/></svg>"#))

        XCTAssertEqual(compact.first?.path.boundingBoxOfPath, CGRect(x: 0.5, y: -0.5, width: 3, height: 2))
        XCTAssertEqual(square.first?.path.boundingBoxOfPath, CGRect(x: 0, y: 0, width: 10, height: 10))
    }

    func testASmoothCurveMirrorsThePreviousControlPoint() throws {
        let shapes = try XCTUnwrap(SVGPathParser.shapes(inMarkup: #"<svg><path d="M0 0C0 10 10 10 10 0S20 -10 20 0"/></svg>"#))
        let bounds = try XCTUnwrap(shapes.first?.path.boundingBoxOfPath)
        let lowestPointOfTheMirroredCurve: CGFloat = -7.5

        XCTAssertEqual(bounds.minX, 0, accuracy: 0.001)
        XCTAssertEqual(bounds.minY, lowestPointOfTheMirroredCurve, accuracy: 0.001)
        XCTAssertEqual(bounds.width, 20, accuracy: 0.001)
        XCTAssertEqual(bounds.height, 15, accuracy: 0.001)
    }
}
