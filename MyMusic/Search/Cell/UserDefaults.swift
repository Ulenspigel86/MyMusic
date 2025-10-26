//
//  UserDefaults.swift
//  MyMusic
//
//  Created by Артем Иванов on 17.07.2025.
//  Copyright © 2025 Артем Иванов. All rights reserved.

import Foundation

extension UserDefaults {

    static let favouriteTrackKey = "favouriteTrackKey"

    func savedTracks() -> [SearchViewModel.Cell] {
        guard let data = data(forKey: Self.favouriteTrackKey) else {
            return []
        }

        do {
            let unarchiver = try NSKeyedUnarchiver(forReadingFrom: data)
            unarchiver.requiresSecureCoding = false

            let any = unarchiver.decodeObject(forKey: NSKeyedArchiveRootObjectKey)
            return any as? [SearchViewModel.Cell] ?? []
        } catch {
            print("Unarchive failed:", error)
            return []
        }
    }
}
