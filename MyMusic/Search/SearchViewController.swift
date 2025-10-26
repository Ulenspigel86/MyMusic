//
//  SearchViewController.swift
//  MyMusic
//
//  Created by Артем Иванов on 05.01.2025.
//  Copyright © 2025 Артем Иванов. All rights reserved.

import UIKit

protocol SearchDisplayLogic: AnyObject {
    func displayData(viewModel: Search.Model.ViewModel.ViewModelData)
}

class SearchViewController: UIViewController, SearchDisplayLogic {

    // MARK: - VIP
    var interactor: SearchBusinessLogic?
    var router: (NSObjectProtocol & SearchRoutingLogic)?

    // MARK: - UI
    @IBOutlet weak var table: UITableView!
    let searchController = UISearchController(searchResultsController: nil)
    private lazy var footerView = FooterView()

    // MARK: - Data
    private var searchViewModel = SearchViewModel(cells: [])
    private var timer: Timer?

    weak var tabBarDelegate: MainTabBarControllerDelegate?

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        configureVIPDependencies()
        setupTable()
        setupSearchBar()
        // чтобы SearchBar не «уезжал» и NavBar не скрывался
        definesPresentationContext = true
        navigationController?.navigationBar.prefersLargeTitles = false
        navigationItem.largeTitleDisplayMode = .never
        // стартовый поиск
        searchBar(searchController.searchBar, textDidChange: "Paul van Dyk")
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)

        let topInset = table.adjustedContentInset.top
        let desiredOffset = CGPoint(x: 0, y: -topInset)
        if table.contentOffset != desiredOffset {
            table.setContentOffset(desiredOffset, animated: false)
        }
    }

    // MARK: - Setup VIP
    private func configureVIPDependencies() {
        let searchViewController = self
        let interactor = SearchInteractor()
        let presenter = SearchPresenter()
        let router = SearchRouter()
        searchViewController.interactor = interactor
        searchViewController.router = router
        interactor.presenter = presenter
        presenter.viewController = searchViewController
        router.viewController = searchViewController
    }

    // MARK: - Setup Table
    private func setupTable() {
        table.register(UITableViewCell.self, forCellReuseIdentifier: "cellId")
        let trackCellNib = UINib(nibName: "TrackCell", bundle: nil)
        table.register(trackCellNib, forCellReuseIdentifier: TrackCell.reuseId)
        table.tableFooterView = footerView

        table.dataSource = self
        table.delegate = self
    }

    // MARK: - Setup SearchBar
    private func setupSearchBar() {
        searchController.obscuresBackgroundDuringPresentation = false
        searchController.hidesNavigationBarDuringPresentation = false
        searchController.searchBar.delegate = self

        navigationItem.searchController = searchController
        navigationItem.hidesSearchBarWhenScrolling = false
    }

    // MARK: - DisplayLogic
    func displayData(viewModel: Search.Model.ViewModel.ViewModelData) {
        switch viewModel {
        case .displayTracks(let vm):
            self.searchViewModel = vm //продумать нейминг
            table.reloadData()
            footerView.hideLoader()
        case .displayFooterView:
            footerView.showLoader()
        }
    }
}

// MARK: - UITableViewDataSource & Delegate
extension SearchViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        searchViewModel.cells.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let trackCell = table.dequeueReusableCell(withIdentifier: TrackCell.reuseId, for: indexPath) as! TrackCell
        let trackViewModel = searchViewModel.cells[indexPath.row]
        trackCell.trackImageView.backgroundColor = .gray
        trackCell.set(viewModel: trackViewModel)
        return trackCell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let trackViewModel = searchViewModel.cells[indexPath.row]
        tabBarDelegate?.maximizeTrackDetailController(viewModel: trackViewModel)
    }

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        84
    }

    func tableView(_ tableView: UITableView, viewForFooterInSection section: Int) -> UIView? {
        let footerLabel = UILabel() //продумать нейминг
        footerLabel.text = "Please enter search term above..."
        footerLabel.font = .systemFont(ofSize: 18, weight: .semibold)
        footerLabel.textAlignment = .center
        return footerLabel
    }

    func tableView(_ tableView: UITableView, heightForFooterInSection section: Int) -> CGFloat {
        searchViewModel.cells.isEmpty ? 250 : 0
    }
}

// MARK: - UISearchBarDelegate
extension SearchViewController: UISearchBarDelegate {
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: false) { [weak self] _ in
            self?.interactor?.makeRequest(
                request: .getTracks(searchTerm: searchText)
            )
        }
    }
}

// MARK: - TrackMovingDelegate
extension SearchViewController: TrackMovingDelegate {
    private func nextTrack(forBackward: Bool) -> SearchViewModel.Cell? {
        guard let selectedIndexPath = table.indexPathForSelectedRow else { return nil }
        let tracksCount = searchViewModel.cells.count
        var nextRow = forBackward ? selectedIndexPath.row - 1 : selectedIndexPath.row + 1
        if nextRow < 0 { nextRow = tracksCount - 1 }
        if nextRow >= tracksCount { nextRow = 0 }
        let nextTrackViewModel = searchViewModel.cells[nextRow]
        table.selectRow(at: IndexPath(row: nextRow, section: 0),
                        animated: false,
                        scrollPosition: .none)
        return nextTrackViewModel
    }

    func moveBackForPreviousTrack() -> SearchViewModel.Cell? {
        nextTrack(forBackward: true)
    }

    func moveForwardForPreviousTrack() -> SearchViewModel.Cell? {
        nextTrack(forBackward: false)
    }
}
