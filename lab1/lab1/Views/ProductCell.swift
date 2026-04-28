import UIKit

final class ProductCell: UITableViewCell {

    static let reuseIdentifier = "ProductCell"

    private let productImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = .placeholder()
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        imageView.layer.cornerRadius = 12
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = .boldSystemFont(ofSize: 16)
        label.numberOfLines = 2
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let categoryLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 13)
        label.textColor = .secondaryLabel
        label.numberOfLines = 1
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let priceLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 15, weight: .semibold)
        label.textColor = .systemBlue
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let textStackView: UIStackView = {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 6
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }()

    private var imageRequestID: UUID?
    private var currentImageURL: String?
    private let imageLoader: ImageLoading = ImageLoader.shared

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        cancelImageLoading()
        currentImageURL = nil
        productImageView.image = .placeholder()
        titleLabel.text = nil
        categoryLabel.text = nil
        priceLabel.text = nil
    }

    func configure(with product: Product) {
        titleLabel.text = product.title
        categoryLabel.text = formatCategory(product.category)
        priceLabel.text = String(format: "$%.2f", product.price)

        let imageURL = product.thumbnail
        currentImageURL = imageURL
        productImageView.image = .placeholder()

        imageRequestID = imageLoader.loadImage(from: imageURL) { [weak self] image in
            guard let self else { return }
            guard self.currentImageURL == imageURL else { return }

            self.productImageView.image = image ?? .placeholder()
        }
    }

    func cancelImageLoading() {
        if let imageRequestID {
            imageLoader.cancelLoad(imageRequestID)
            self.imageRequestID = nil
        }
    }

    private func formatCategory(_ category: String) -> String {
        category
            .replacingOccurrences(of: "-", with: " ")
            .capitalized
    }

    private func setupUI() {
        accessoryType = .disclosureIndicator
        selectionStyle = .none

        contentView.addSubview(productImageView)
        contentView.addSubview(textStackView)

        textStackView.addArrangedSubview(titleLabel)
        textStackView.addArrangedSubview(categoryLabel)
        textStackView.addArrangedSubview(priceLabel)

        NSLayoutConstraint.activate([
            productImageView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            productImageView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 10),
            productImageView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -10),
            productImageView.widthAnchor.constraint(equalToConstant: 80),
            productImageView.heightAnchor.constraint(equalToConstant: 80),

            textStackView.leadingAnchor.constraint(equalTo: productImageView.trailingAnchor, constant: 12),
            textStackView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            textStackView.centerYAnchor.constraint(equalTo: productImageView.centerYAnchor)
        ])
    }
}
