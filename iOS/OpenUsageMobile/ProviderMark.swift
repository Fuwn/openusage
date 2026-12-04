import UIKit

/// iOS has no public loader for SVG files, so a bundled mark is drawn from its path data.
struct ProviderMark {
    private let shapes: [SVGShape]
    private let bounds: CGRect

    init?(contentsOf url: URL) {
        guard let markup = try? String(contentsOf: url, encoding: .utf8),
              let shapes = SVGPathParser.shapes(inMarkup: markup)
        else { return nil }

        let shapeBounds = shapes.map(\.path.boundingBoxOfPath)

        guard let firstBounds = shapeBounds.first else { return nil }

        let markBounds = shapeBounds.dropFirst().reduce(firstBounds) { $0.union($1) }

        guard markBounds.width > 0, markBounds.height > 0 else { return nil }

        self.shapes = shapes
        self.bounds = markBounds
    }

    func fitted(side: CGFloat, inset: CGFloat) -> UIImage {
        let size = CGSize(width: side, height: side)
        let image = UIGraphicsImageRenderer(size: size).image { rendererContext in
            let context = rendererContext.cgContext
            let target = CGRect(origin: .zero, size: size).insetBy(dx: side * inset, dy: side * inset)
            let scale = min(target.width / bounds.width, target.height / bounds.height)

            context.translateBy(x: target.midX - bounds.midX * scale, y: target.midY - bounds.midY * scale)
            context.scaleBy(x: scale, y: scale)
            context.setFillColor(UIColor.black.cgColor)

            for shape in shapes {
                context.addPath(shape.path)
                context.fillPath(using: shape.usesEvenOddFill ? .evenOdd : .winding)
            }
        }

        return image.withRenderingMode(.alwaysTemplate)
    }
}
