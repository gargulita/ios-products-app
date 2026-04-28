import UIKit

final class ProductsViewController: UIViewController {

    private let networkService: NetworkServiceProtocol = NetworkService.shared

    private var products: [Product] = []

    private let refreshControl = UIRefreshControl()

    private let tableView: UITableView = {
        let tableView = UITableView()
        tableView.register(ProductCell.self, forCellReuseIdentifier: ProductCell.reuseIdentifier)
        tableView.rowHeight = 100
        tableView.translatesAutoresizingMaskIntoConstraints = false
        return tableView
    }()

    private let activityIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .large)
        indicator.hidesWhenStopped = true
        indicator.translatesAutoresizingMaskIntoConstraints = false
        return indicator
    }()

    private let errorLabel: UILabel = {
        let label = UILabel()
        label.textAlignment = .center
        label.textColor = .systemRed
        label.numberOfLines = 0
        label.isHidden = true
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupTableView()
        loadProducts(showLoader: true)
    }

    @objc
    private func didTapReload() {
        loadProducts(showLoader: true)
    }

    @objc
    private func didTapClearCache() {
        for cell in tableView.visibleCells {
            (cell as? ProductCell)?.cancelImageLoading()
        }

        ImageCache.shared.clear()
        tableView.reloadData()

        let alert = UIAlertController(
            title: "Кэш очищен",
            message: "Кэш картинок успешно очищен",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }

    @objc
    private func didPullToRefresh() {
        products.removeAll()
        tableView.reloadData()
        loadProducts(showLoader: false)
    }

    private func loadProducts(showLoader: Bool) {
        errorLabel.isHidden = true

        if showLoader {
            activityIndicator.startAnimating()
        }

        networkService.fetchClothingProducts { [weak self] result in
            guard let self else { return }

            self.activityIndicator.stopAnimating()
            self.refreshControl.endRefreshing()

            switch result {
            case .success(let products):
                self.products = products
                self.errorLabel.isHidden = true
                self.tableView.reloadData()

            case .failure(let error):
                self.products = []
                self.tableView.reloadData()
                self.errorLabel.text = error.message
                self.errorLabel.isHidden = false
            }
        }
    }

    private func setupUI() {
        title = "Clothing Store"
        view.backgroundColor = .systemBackground

        navigationItem.rightBarButtonItems = [
            UIBarButtonItem(title: "Clear Cache", style: .plain, target: self, action: #selector(didTapClearCache)),
            UIBarButtonItem(title: "Reload", style: .plain, target: self, action: #selector(didTapReload))
        ]

        view.addSubview(tableView)
        view.addSubview(activityIndicator)
        view.addSubview(errorLabel)

        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            activityIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor),

            errorLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            errorLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            errorLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }

    private func setupTableView() {
        tableView.dataSource = self
        tableView.delegate = self

        refreshControl.addTarget(self, action: #selector(didPullToRefresh), for: .valueChanged)
        tableView.refreshControl = refreshControl
    }
}

extension ProductsViewController: UITableViewDataSource {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        products.count
    }

    func tableView(
        _ tableView: UITableView,
        cellForRowAt indexPath: IndexPath
    ) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(
            withIdentifier: ProductCell.reuseIdentifier,
            for: indexPath
        ) as? ProductCell else {
            return UITableViewCell()
        }

        let product = products[indexPath.row]
        cell.configure(with: product)
        return cell
    }
}

extension ProductsViewController: UITableViewDelegate {

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let product = products[indexPath.row]
        let detailVC = ProductDetailViewController(product: product)
        navigationController?.pushViewController(detailVC, animated: true)
    }

    func tableView(
        _ tableView: UITableView,
        didEndDisplaying cell: UITableViewCell,
        forRowAt indexPath: IndexPath
    ) {
        (cell as? ProductCell)?.cancelImageLoading()
    }
}
