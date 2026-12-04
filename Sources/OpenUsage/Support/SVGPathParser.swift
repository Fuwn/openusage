import CoreGraphics
import Foundation

struct SVGShape {
    let path: CGPath
    let usesEvenOddFill: Bool
}

enum SVGPathParser {
    static func shapes(inMarkup markup: String) -> [SVGShape]? {
        var shapes: [SVGShape] = []

        for element in markup.matches(of: /<path\b[^>]*>/) {
            let attributes = String(element.output)

            guard let pathData = attributes.firstMatch(of: /\sd="([^"]*)"/)?.output.1,
                  let shapePath = path(from: String(pathData))
            else { return nil }

            shapes.append(SVGShape(path: shapePath, usesEvenOddFill: attributes.contains(/fill-rule="evenodd"/)))
        }

        return shapes
    }

    private static func path(from data: String) -> CGPath? {
        var tokens = PathTokens(data: data)
        let path = CGMutablePath()
        var current = CGPoint.zero
        var subpathStart = CGPoint.zero
        var lastCubicControl: CGPoint?
        var command: Character?

        while true {
            tokens.skipSeparators()

            guard let next = tokens.peek else { return path }

            if next.isLetter {
                command = next
                tokens.advance()
            } else if command == nil {
                return nil
            }

            guard let activeCommand = command else { return nil }

            let isRelative = activeCommand.isLowercase
            let origin = isRelative ? current : .zero
            var cubicControl: CGPoint?

            switch activeCommand {
            case "M", "m":
                guard let point = tokens.point(relativeTo: origin) else { return nil }

                path.move(to: point)

                current = point
                subpathStart = point
                command = isRelative ? "l" : "L"
            case "L", "l":
                guard let point = tokens.point(relativeTo: origin) else { return nil }

                path.addLine(to: point)

                current = point
            case "H", "h":
                guard let x = tokens.number() else { return nil }

                current = CGPoint(x: isRelative ? current.x + x : x, y: current.y)

                path.addLine(to: current)
            case "V", "v":
                guard let y = tokens.number() else { return nil }

                current = CGPoint(x: current.x, y: isRelative ? current.y + y : y)

                path.addLine(to: current)
            case "C", "c":
                guard let first = tokens.point(relativeTo: origin),
                      let second = tokens.point(relativeTo: origin),
                      let end = tokens.point(relativeTo: origin)
                else { return nil }

                path.addCurve(to: end, control1: first, control2: second)

                cubicControl = second
                current = end
            case "S", "s":
                guard let second = tokens.point(relativeTo: origin),
                      let end = tokens.point(relativeTo: origin)
                else { return nil }

                let first = lastCubicControl.map { CGPoint(x: 2 * current.x - $0.x, y: 2 * current.y - $0.y) } ?? current

                path.addCurve(to: end, control1: first, control2: second)

                cubicControl = second
                current = end
            case "Q", "q":
                guard let control = tokens.point(relativeTo: origin),
                      let end = tokens.point(relativeTo: origin)
                else { return nil }

                path.addQuadCurve(to: end, control: control)

                current = end
            case "Z", "z":
                path.closeSubpath()

                current = subpathStart
                command = nil
            default:
                return nil
            }

            lastCubicControl = cubicControl
        }
    }

    private struct PathTokens {
        private let characters: [Character]
        private var index = 0

        init(data: String) {
            characters = Array(data)
        }

        var peek: Character? { index < characters.count ? characters[index] : nil }

        mutating func advance() {
            index += 1
        }

        mutating func skipSeparators() {
            while let character = peek, character == "," || character.isWhitespace {
                index += 1
            }
        }

        mutating func point(relativeTo origin: CGPoint) -> CGPoint? {
            guard let x = number(), let y = number() else { return nil }

            return CGPoint(x: origin.x + x, y: origin.y + y)
        }

        /// A number as SVG writes it, where `1.5-2` is two numbers and so is `.5.5`.
        mutating func number() -> CGFloat? {
            skipSeparators()

            let start = index
            var seenDot = false
            var seenExponent = false

            if let sign = peek, sign == "-" || sign == "+" { index += 1 }

            while let character = peek {
                if character.isASCII, character.isNumber {
                    index += 1
                } else if character == ".", !seenDot, !seenExponent {
                    seenDot = true
                    index += 1
                } else if character == "e" || character == "E", !seenExponent {
                    seenExponent = true
                    index += 1

                    if let sign = peek, sign == "-" || sign == "+" { index += 1 }
                } else {
                    break
                }
            }

            return Double(String(characters[start..<index])).map { CGFloat($0) }
        }
    }
}
