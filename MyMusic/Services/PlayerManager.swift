//
//  PlayerManager.swift
//  MyMusic
//
//  Created by Артем Иванов on 22.10.2025.
//  Copyright © 2025 Артем Иванов. All rights reserved.
//

import AVFoundation

final class PlayerManager {
    // MARK: - Shared
    static let shared = PlayerManager()

    // MARK: - Properties
    let player = AVPlayer()

    private(set) var currentTrack: SearchViewModel.Cell?
    private(set) var isPlaying = false
    var isShuffle = false
    var isRepeat = false

    // MARK: - Initialization
    private init() {
        player.automaticallyWaitsToMinimizeStalling = false
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(trackDidFinishPlaying),
            name: .AVPlayerItemDidPlayToEndTime,
            object: nil
        )
    }

    // MARK: - Playback Controls
    func play(track: SearchViewModel.Cell) {
        guard let urlString = track.previewUrl, let url = URL(string: urlString) else { return }
        currentTrack = track
        let item = AVPlayerItem(url: url)
        player.replaceCurrentItem(with: item)
        player.play()
        isPlaying = true
        notifyStateChange()
    }

    func pause() {
        player.pause()
        isPlaying = false
        notifyStateChange()
    }

    func togglePlayPause() {
        if isPlaying {
            pause()
        } else if let track = currentTrack {
            play(track: track)
        }
    }

    func setTrackWithoutPlaying(_ track: SearchViewModel.Cell) {
        currentTrack = track
        notifyStateChange()
    }

    // MARK: - Notification Handlers
    @objc private func trackDidFinishPlaying() {
        isPlaying = false
        notifyStateChange()
    }

    // MARK: - Helpers
    private func notifyStateChange() {
        NotificationCenter.default.post(name: .playerStateChanged, object: nil)
    }
}

extension Notification.Name {
    static let playerStateChanged = Notification.Name("playerStateChanged")
}
