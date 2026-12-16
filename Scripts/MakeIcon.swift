import AppKit

@main
struct MakeIcon {
    static func main() throws {
        let output = URL(fileURLWithPath: CommandLine.arguments[1])
        for points in [16, 32, 128, 256, 512] {
            for scale in [1, 2] {
                let size = points * scale
                let c = CGContext(data: nil, width: size, height: size, bitsPerComponent: 8,
                                  bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(),
                                  bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
                let factor = CGFloat(size) / 128
                c.translateBy(x: 0, y: CGFloat(size))
                c.scaleBy(x: factor, y: -factor)
                let background = CGPath(roundedRect: CGRect(x: 11, y: 11, width: 106, height: 106),
                                        cornerWidth: 24, cornerHeight: 24, transform: nil)
                c.setFillColor(CGColor(srgbRed: 0.12, green: 0.16, blue: 0.24, alpha: 1))
                c.addPath(background)
                c.fillPath()
                c.translateBy(x: 16, y: 20)
                c.scaleBy(x: 0.87, y: 0.87)
                AnimalArt.draw(in: c)
                let rep = NSBitmapImageRep(cgImage: c.makeImage()!)
                let filename = "icon_\(points)x\(points)" + (scale == 2 ? "@2x" : "") + ".png"
                try rep.representation(using: .png, properties: [:])!.write(to: output.appendingPathComponent(filename))
            }
        }
    }
}
