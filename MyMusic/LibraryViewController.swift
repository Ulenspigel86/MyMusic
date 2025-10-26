//
//  Library.swift
//  MyMusic
//
//  Created by Артем Иванов on 17.07.2025.
//  Copyright © 2025 Артем Иванов. All rights reserved.

import UIKit

final class LibraryViewController: UIViewController {
    // MARK: - UI
    private let tableView = UITableView(frame: .zero, style: .plain)
    
    private let playButton = UIButton(type: .system)
    private let updateButton = UIButton(type: .system)
    private let shuffleButton = UIButton(type: .system)
    private let repeatButton = UIButton(type: .system)
    
    // MARK: - Data
    private var tracks: [SearchViewModel.Cell] = UserDefaults.standard.savedTracks()
    private var currentTrack: SearchViewModel.Cell?
    
    var tabBarDelegate: MainTabBarControllerDelegate?
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        
        title = "Library"
        navigationController?.navigationBar.prefersLargeTitles = false
        view.backgroundColor = .systemBackground
        
        setupButtons()
        setupTableView()
        setupObservers()
    }

    // MARK: - Actions
    @objc private func playTapped() {
        guard !tracks.isEmpty else { return }
        let playbackManager = PlayerManager.shared

        if playbackManager.isPlaying {
            playbackManager.pause()
            return
        }

        currentTrack = currentTrack ?? tracks.first
        guard let selectedTrack = currentTrack else { return }

        playbackManager.play(track: selectedTrack)

        if let mainTab = tabBarDelegate as? MainTabBarController {
            mainTab.trackDetailView.delegate = self
        }
        tabBarDelegate?.maximizeTrackDetailController(viewModel: selectedTrack)
    }

    @objc private func updateTapped() {
        tracks = UserDefaults.standard.savedTracks()
        tableView.reloadData()
    }
    
    @objc private func shuffleTapped() {
        guard !tracks.isEmpty else { return }
        PlayerManager.shared.isShuffle.toggle()
        setShuffleEnabled(PlayerManager.shared.isShuffle)
    }
    
    @objc private func repeatTapped() {
        guard !tracks.isEmpty else { return }
        PlayerManager.shared.isRepeat.toggle()
        setRepeatEnabled(PlayerManager.shared.isRepeat)
    }
    
    @objc private func updatePlayButtonState() {
        let playbackManager = PlayerManager.shared
        playButton.backgroundColor = playbackManager.isPlaying ? .systemRed : .systemGray
        let playPauseIcon = playbackManager.isPlaying ? "pause.fill" : "play.fill"
        playButton.setImage(UIImage(systemName: playPauseIcon), for: .normal)
    }

    @objc private func trackDidFinishPlaying() {
        _ = moveForwardForPreviousTrack()
        guard let nowPlayingTrack = currentTrack else { return }
        tabBarDelegate?.maximizeTrackDetailController(viewModel: nowPlayingTrack)
    }

    // MARK: - Private Methods
    private func setShuffleEnabled(_ isShuffleEnabled: Bool) {
        shuffleButton.backgroundColor = isShuffleEnabled ? .systemRed : .systemGray
        shuffleButton.setImage(UIImage(systemName: isShuffleEnabled ? "shuffle.circle.fill" : "shuffle"), for: .normal)
    }
    
    private func setRepeatEnabled(_ isRepeatEnabled: Bool) {
        repeatButton.backgroundColor = isRepeatEnabled ? .systemRed : .systemGray
        repeatButton.setImage(UIImage(systemName: isRepeatEnabled ? "repeat.circle.fill" : "repeat"), for: .normal)
    }
    
    private func deleteTrack(_ trackToDelete: SearchViewModel.Cell) {
        guard let trackIndex = tracks.firstIndex(of: trackToDelete) else { return }
        tracks.remove(at: trackIndex)
        saveTracks()
        tableView.reloadData()
    }

    private func saveTracks() {
        guard let archivedTracksData = try? NSKeyedArchiver.archivedData(
            withRootObject: tracks,
            requiringSecureCoding: false
        ) else { return }

        UserDefaults.standard.set(archivedTracksData, forKey: UserDefaults.favouriteTrackKey)
    }

    private func setupObservers() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(updatePlayButtonState),
            name: .playerStateChanged,
            object: nil
        )

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(trackDidFinishPlaying),
            name: .AVPlayerItemDidPlayToEndTime,
            object: PlayerManager.shared.player.currentItem
        )
    }
}

// MARK: - UITableViewDataSource & Delegate
extension LibraryViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return tracks.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: TrackCell.reuseId, for: indexPath) as? TrackCell else {
            return UITableViewCell()
        }
        let track = tracks[indexPath.row]
        cell.set(viewModel: track)
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        currentTrack = tracks[indexPath.row]
        if let track = currentTrack {
            PlayerManager.shared.play(track: track)
            if let tabDelegate = tabBarDelegate as? MainTabBarController {
                tabDelegate.trackDetailView.delegate = self
            }
            tabBarDelegate?.maximizeTrackDetailController(viewModel: track)
        }
    }
    
    func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        let deleteAction = UIContextualAction(style: .destructive, title: "Delete") { _, _, completion in
            let track = self.tracks[indexPath.row]
            self.deleteTrack(track)
            completion(true)
        }
        return UISwipeActionsConfiguration(actions: [deleteAction])
    }
}

// MARK: - TrackMovingDelegate
extension LibraryViewController: TrackMovingDelegate { // в расшерении продумать нейминг и посмотреть на красоту
    func moveBackForPreviousTrack() -> SearchViewModel.Cell? {
        guard !tracks.isEmpty, let current = currentTrack else { return nil }
        
        if PlayerManager.shared.isRepeat { return current }
        if PlayerManager.shared.isShuffle {
            if let randomTrack = tracks.randomElement() {
                currentTrack = randomTrack
                PlayerManager.shared.play(track: randomTrack)
                return randomTrack
            }
            return nil
        }
        
        guard let idx = tracks.firstIndex(of: current) else { return nil }
        let prevIdx = idx == 0 ? tracks.count - 1 : idx - 1
        let prev = tracks[prevIdx]
        currentTrack = prev
        PlayerManager.shared.play(track: prev)
        return prev
    }
    
    func moveForwardForPreviousTrack() -> SearchViewModel.Cell? {
        guard !tracks.isEmpty, let current = currentTrack else { return nil }
        
        if PlayerManager.shared.isRepeat { return current }
        if PlayerManager.shared.isShuffle {
            if let randomTrack = tracks.randomElement() {
                currentTrack = randomTrack
                PlayerManager.shared.play(track: randomTrack)
                return randomTrack
            }
            return nil
        }
        
        guard let idx = tracks.firstIndex(of: current) else { return nil }
        let nextIdx = idx == tracks.count - 1 ? 0 : idx + 1
        let next = tracks[nextIdx]
        currentTrack = next
        PlayerManager.shared.play(track: next)
        return next
    }
}

// MARK: - Setup Buttons
extension LibraryViewController {
    private func setupButtons() {
        let controlsHeaderView  = UIView()
        controlsHeaderView .translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(controlsHeaderView )

        configureButton(playButton, title: "Play", systemImage: "play.fill", color: .systemGray, action: #selector(playTapped))
        configureButton(updateButton, title: "Update", systemImage: "arrow.clockwise", color: .systemGray, action: #selector(updateTapped))
        configureButton(shuffleButton, title: "Shuffle", systemImage: "shuffle", color: .systemGray, action: #selector(shuffleTapped))
        configureButton(repeatButton, title: "Repeat", systemImage: "repeat", color: .systemGray, action: #selector(repeatTapped))

        let controlButtonsStackView = UIStackView(arrangedSubviews: [playButton, updateButton, shuffleButton, repeatButton]) //подумать над неймингом
        controlButtonsStackView.axis = .horizontal
        controlButtonsStackView.spacing = 10
        controlButtonsStackView.distribution = .fillEqually
        controlButtonsStackView.translatesAutoresizingMaskIntoConstraints = false

        controlsHeaderView .addSubview(controlButtonsStackView)

        NSLayoutConstraint.activate([
            controlsHeaderView .topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            controlsHeaderView .leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 10),
            controlsHeaderView .trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -10),
            controlsHeaderView .heightAnchor.constraint(equalToConstant: 40),

            controlButtonsStackView.topAnchor.constraint(equalTo: controlsHeaderView .topAnchor),
            controlButtonsStackView.leadingAnchor.constraint(equalTo: controlsHeaderView .leadingAnchor),
            controlButtonsStackView.trailingAnchor.constraint(equalTo: controlsHeaderView .trailingAnchor),
            controlButtonsStackView.bottomAnchor.constraint(equalTo: controlsHeaderView .bottomAnchor)
        ])
    }

    private func configureButton(_ controlButton: UIButton, title: String, systemImage: String, color: UIColor, action: Selector) {
        let symbolConfig = UIImage.SymbolConfiguration(pointSize: 14, weight: .medium)
        let symbolImage = UIImage(systemName: systemImage, withConfiguration: symbolConfig)
        controlButton.setImage(symbolImage, for: .normal)
        controlButton.setTitle(" " + title, for: .normal)
        controlButton.tintColor = .white
        controlButton.setTitleColor(.white, for: .normal)
        controlButton.backgroundColor = color
        controlButton.layer.cornerRadius = 5
        controlButton.addTarget(self, action: action, for: .touchUpInside)
    }
}

// MARK: - Setup TableView
extension LibraryViewController {
    private func setupTableView() {
        tableView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(tableView)

        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 50),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])

        tableView.register(UINib(nibName: "TrackCell", bundle: nil), forCellReuseIdentifier: TrackCell.reuseId)
        tableView.dataSource = self
        tableView.delegate = self
        tableView.separatorInset = UIEdgeInsets(top: 0, left: 80, bottom: 0, right: 10)
        tableView.rowHeight = 80
    }
}
