//
//  TrackDetailView.swift
//  MyMusic
//
//  Created by Артем Иванов on 13.07.2025.
//  Copyright © 2025 Артем Иванов. All rights reserved.
//

import UIKit
import SDWebImage
import AVKit

protocol TrackMovingDelegate {
    func moveBackForPreviousTrack() -> SearchViewModel.Cell?
    func moveForwardForPreviousTrack() -> SearchViewModel.Cell?
}

class TrackDetailView: UIView {
    
    // MARK: - IBOutlets
    @IBOutlet weak var miniTrackView: UIView!
    @IBOutlet weak var trackImageView: UIImageView!
    @IBOutlet weak var miniTrackImageView: UIImageView!
    @IBOutlet weak var maximizedStackView: UIStackView!
    
    @IBOutlet weak var miniTrackTitleLabel: UILabel!
    @IBOutlet weak var currentTimeLabel: UILabel!
    @IBOutlet weak var durationLabel: UILabel!
    @IBOutlet weak var trackTiteLabel: UILabel!
    @IBOutlet weak var authorTitleLabel: UILabel!
    
    @IBOutlet weak var playPauseButton: UIButton!
    @IBOutlet weak var miniGoForwardButton: UIButton!
    @IBOutlet weak var miniPlayPauseButton: UIButton!
    
    @IBOutlet weak var currentTimeSlider: UISlider!
    @IBOutlet weak var volumeSlider: UISlider!
    
    // MARK: - Properties
    var delegate: TrackMovingDelegate?
    weak var tabBarDelegate: MainTabBarControllerDelegate?
    private var isMaximizedState: Bool = false
    
    // MARK: - Lifecycle
    override func awakeFromNib() {
        super.awakeFromNib()
        
        let scale: CGFloat = 0.8
        trackImageView.transform = CGAffineTransform(scaleX: scale, y: scale)
        trackImageView.backgroundColor = .lightGray
        trackImageView.layer.cornerRadius = 10
        
        setupGestures()
        
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(updateUIFromPlayerManager),
            name: .playerStateChanged,
            object: nil
        )
    }
    
    // MARK: - Public Methods
    func set(viewModel: SearchViewModel.Cell) {
        miniTrackTitleLabel.text = viewModel.trackName
        trackTiteLabel.text = viewModel.trackName
        authorTitleLabel.text = viewModel.artistName
        
        let highResArtworkUrlString = viewModel.iconUrlString?.replacingOccurrences(of: "100x100", with: "600x600")
        if let url = URL(string: highResArtworkUrlString ?? "") {
            miniTrackImageView.sd_setImage(with: url)
            trackImageView.sd_setImage(with: url)
        }
        
        PlayerManager.shared.play(track: viewModel)
        monitorStartTime()
        observePlayerCurrentTime()
    }
    
    func notifyMaximized() { isMaximizedState = true }
    func notifyMinimized() { isMaximizedState = false }
    
    // MARK: - Setup Gestures
    private func setupGestures() {
        miniTrackView.addGestureRecognizer(
            UITapGestureRecognizer(target: self, action: #selector(handleTapMaximized))
        )
        
        miniTrackView.addGestureRecognizer(
            UIPanGestureRecognizer(target: self, action: #selector(handlePan))
        )
        
        addGestureRecognizer(
            UIPanGestureRecognizer(target: self, action: #selector(handleDismissalPan))
        )
    }
    
    // MARK: - Player State Updates
    @objc private func updateUIFromPlayerManager() {
        let playbackManager = PlayerManager.shared
        
        if let nowPlayingTrack = playbackManager.currentTrack {
            miniTrackTitleLabel.text = nowPlayingTrack.trackName
            trackTiteLabel.text = nowPlayingTrack.trackName
            authorTitleLabel.text = nowPlayingTrack.artistName
        }
        
        let playPauseIconName = playbackManager.isPlaying ? "pause.fill" : "play.fill"
        playPauseButton.setImage(UIImage(systemName: playPauseIconName), for: .normal)
        miniPlayPauseButton.setImage(UIImage(systemName: playPauseIconName), for: .normal)
    }
    
    // MARK: - Animations
    private func enlargeTrackImageView() {
        UIView.animate(
            withDuration: 1,
            delay: 0,
            usingSpringWithDamping: 0.5,
            initialSpringVelocity: 1,
            options: .curveEaseInOut,
            animations: { self.trackImageView.transform = .identity }
        )
    }
    
    private func reduceTrackImageView() {
        UIView.animate(
            withDuration: 1,
            delay: 0,
            usingSpringWithDamping: 0.5,
            initialSpringVelocity: 1,
            options: .curveEaseInOut,
            animations: {
                let scale: CGFloat = 0.8
                self.trackImageView.transform = CGAffineTransform(scaleX: scale, y: scale)
            }
        )
    }
    
    // MARK: - Gesture Handlers
    @objc private func handleTapMaximized() {
        tabBarDelegate?.maximizeTrackDetailController(viewModel: nil)
    }
    
    @objc private func handlePan(_ gesture: UIPanGestureRecognizer) {
        switch gesture.state {
        case .changed:
            let translation = gesture.translation(in: superview)
            transform = CGAffineTransform(translationX: 0, y: translation.y)
            miniTrackView.alpha = max(1 + translation.y / 200, 0)
            maximizedStackView.alpha = -translation.y / 200
        case .ended:
            let translation = gesture.translation(in: superview)
            let velocity = gesture.velocity(in: superview)
            UIView.animate(withDuration: 0.5,
                           delay: 0,
                           usingSpringWithDamping: 0.7,
                           initialSpringVelocity: 1,
                           options: .curveEaseOut,
                           animations: {
                self.transform = .identity
                if translation.y < -200 || velocity.y < -500 {
                    self.tabBarDelegate?.maximizeTrackDetailController(viewModel: nil)
                } else {
                    self.miniTrackView.alpha = 1
                    self.maximizedStackView.alpha = 0
                }
            })
        default: break
        }
    }
    
    @objc private func handleDismissalPan(_ gesture: UIPanGestureRecognizer) {
        switch gesture.state {
        case .changed:
            let translation = gesture.translation(in: superview)
            maximizedStackView.transform = CGAffineTransform(translationX: 0, y: translation.y)
        case .ended:
            let translation = gesture.translation(in: superview)
            UIView.animate(withDuration: 0.5,
                           delay: 0,
                           usingSpringWithDamping: 0.7,
                           initialSpringVelocity: 1,
                           options: .curveEaseInOut,
                           animations: {
                self.maximizedStackView.transform = .identity
                if translation.y > 50 {
                    self.tabBarDelegate?.minimizeTrackDetailController()
                }
            })
        default: break
        }
    }
    
    // MARK: - Time Observation
    private func monitorStartTime() {
        let time = CMTimeMake(value: 1, timescale: 3)
        PlayerManager.shared.player.addBoundaryTimeObserver(forTimes: [NSValue(time: time)], queue: .main) { [weak self] in
            self?.enlargeTrackImageView()
        }
    }
    
    private func observePlayerCurrentTime() {
        let interval = CMTimeMake(value: 1, timescale: 2)
        PlayerManager.shared.player.addPeriodicTimeObserver(forInterval: interval, queue: .main) { [weak self] time in
            guard let self = self else { return }
            self.currentTimeLabel.text = time.toDisplayString()
            let durationTime = PlayerManager.shared.player.currentItem?.duration
            let currentDurationText = ((durationTime ?? CMTimeMake(value: 1, timescale: 1)) - time).toDisplayString()
            self.durationLabel.text = "\(currentDurationText)"
            self.updateCurrentTimeSlider()
        }
    }
    
    private func updateCurrentTimeSlider() {
        let currentTimeSeconds = CMTimeGetSeconds(PlayerManager.shared.player.currentTime())
        let durationSeconds = CMTimeGetSeconds(PlayerManager.shared.player.currentItem?.duration ?? CMTimeMake(value: 1, timescale: 1))
        let percentage = currentTimeSeconds / durationSeconds
        currentTimeSlider.value = Float(percentage)
    }
    
    // MARK: - IBActions
    @IBAction func dragDownButtonTapped(_ sender: Any) {
        tabBarDelegate?.minimizeTrackDetailController()
    }
    
    @IBAction func handleCurrentTimerSlider(_ sender: Any) {
        let percentage = currentTimeSlider.value
        guard let duration = PlayerManager.shared.player.currentItem?.duration else { return }
        let durationInSeconds = CMTimeGetSeconds(duration)
        let seekTimeInSeconds = Float64(percentage) * durationInSeconds
        let seekTime = CMTimeMakeWithSeconds(seekTimeInSeconds, preferredTimescale: 1)
        PlayerManager.shared.player.seek(to: seekTime)
    }
    
    @IBAction func handleVolumeSlider(_ sender: Any) {
        PlayerManager.shared.player.volume = volumeSlider.value
    }
    
    @IBAction func previousTrack(_ sender: Any) {
        if let previousTrackViewModel = delegate?.moveBackForPreviousTrack() {
            set(viewModel: previousTrackViewModel)
        }
    }
    
    @IBAction func nextTrack(_ sender: Any) {
        if let nextTrackViewModel = delegate?.moveForwardForPreviousTrack() {
            set(viewModel: nextTrackViewModel)
        }
    }
    
    @IBAction func playPauseAction(_ sender: Any) {
        PlayerManager.shared.togglePlayPause()
    }
}
