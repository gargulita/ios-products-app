import UIKit

extension UIImage {
    static func placeholder(size: CGSize = CGSize(width: 80, height: 80)) -> UIImage {
        let renderer = UIGraphicsImageRenderer(size: size)

        return renderer.image { context in
            UIColor.systemGray5.setFill()
            context.fill(CGRect(origin: .zero, size: size))

            let iconConfig = UIImage.SymbolConfiguration(pointSize: min(size.width, size.height) * 0.4, weight: .regular)
            let icon = UIImage(systemName: "photo", withConfiguration: iconConfig)
            let iconSize = CGSize(width: size.width * 0.4, height: size.height * 0.4)
            let iconOrigin = CGPoint(
                x: (size.width - iconSize.width) / 2,
                y: (size.height - iconSize.height) / 2
            )

            UIColor.systemGray2.setFill()
            icon?.draw(in: CGRect(origin: iconOrigin, size: iconSize))
        }
    }
}
