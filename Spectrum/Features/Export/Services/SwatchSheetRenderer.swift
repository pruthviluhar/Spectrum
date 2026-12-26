import UIKit

enum SwatchSheetRenderer {
    static func render(name: String, colors: [String]) -> UIImage {
        let size = CGSize(width: 960, height: 206 + colors.count * 126)
        let format = UIGraphicsImageRendererFormat()
        format.opaque = true
        format.scale = 1
        return UIGraphicsImageRenderer(size: size, format: format).image { ctx in
            UIColor.white.setFill()
            ctx.fill(CGRect(origin: .zero, size: size))
            func text(_ string: String, _ rect: CGRect, _ font: UIFont, _ color: UIColor) {
                let style = NSMutableParagraphStyle()
                style.lineBreakMode = .byTruncatingTail
                (string as NSString).draw(
                    in: rect, withAttributes: [.font: font, .foregroundColor: color, .paragraphStyle: style])
            }
            text(
                "S P E C T R U M    /    sRGB", CGRect(x: 48, y: 36, width: 864, height: 32),
                .systemFont(ofSize: 22, weight: .bold), .darkGray)
            text(
                name, CGRect(x: 48, y: 74, width: 864, height: 70), .systemFont(ofSize: 50, weight: .bold), .black)
            for (i, hex) in colors.enumerated() {
                let ink = Ink(hex)
                let y = CGFloat(164 + i * 126)
                UIColor(red: ink.r, green: ink.g, blue: ink.b, alpha: 1).setFill()
                let path = UIBezierPath(
                    roundedRect: CGRect(x: 48, y: y, width: 500, height: 112), cornerRadius: 18)
                path.fill()
                UIColor.black.withAlphaComponent(0.1).setStroke()
                path.stroke()
                text(
                    "#" + ink.hex, CGRect(x: 586, y: y + 18, width: 320, height: 50),
                    .monospacedSystemFont(ofSize: 36, weight: .semibold), .black)
                text(
                    ink.formatted("RGB"), CGRect(x: 586, y: y + 68, width: 340, height: 36),
                    .monospacedSystemFont(ofSize: 24, weight: .regular), .darkGray)
            }
        }
    }
}
