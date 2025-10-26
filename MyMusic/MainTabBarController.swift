//
//  MainTabBarController.swift
//  MyMusic
//
//  Created by Артем Иванов on 05.01.2025.
//  Copyright © 2025 Артем Иванов. All rights reserved.

import UIKit

protocol MainTabBarControllerDelegate: AnyObject {
    func minimizeTrackDetailController()
    func maximizeTrackDetailController(viewModel: SearchViewModel.Cell?)
    func hideTrackDetailController()
}

class MainTabBarController: UITabBarController {
    // MARK: - Constraints
    private var hiddenTopConstraint: NSLayoutConstraint!
    private var miniHeightConstraint: NSLayoutConstraint!
    private var miniBottomConstraint: NSLayoutConstraint!
    private var maximizedTopConstraint: NSLayoutConstraint!
    private var maximizedBottomConstraint: NSLayoutConstraint!
    
    // MARK: - Child View Controllers
    let searchVC: SearchViewController = SearchViewController.loadFromStoryboard()
    let trackDetailView: TrackDetailView = TrackDetailView.loadFromNib()
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        
        view.backgroundColor = .systemBackground
        tabBar.tintColor = #colorLiteral(red: 1, green: 0, blue: 0.3776, alpha: 1)
        tabBar.isTranslucent = false
        tabBar.barTintColor = .white

        if #available(iOS 15.0, *) {
            let tabBarAppearance  = UITabBarAppearance() // подумать над неймингом
            tabBarAppearance .configureWithOpaqueBackground()
            tabBarAppearance .backgroundColor = .white
            tabBarAppearance .shadowColor = .lightGray
            tabBar.standardAppearance = tabBarAppearance 
            tabBar.scrollEdgeAppearance = tabBarAppearance 
        }
        setupTrackDetailView()
        setupViewControllers()
    }
    
    // MARK: - Setup Track Detail View
    private func setupTrackDetailView() {
        trackDetailView.translatesAutoresizingMaskIntoConstraints = false
        trackDetailView.backgroundColor = .systemBackground
        trackDetailView.tabBarDelegate = self
        trackDetailView.delegate = searchVC
        
        view.insertSubview(trackDetailView, belowSubview: tabBar)
        
        NSLayoutConstraint.activate([
            trackDetailView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            trackDetailView.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])
        
        let miniHeight: CGFloat = 64
        
        hiddenTopConstraint = trackDetailView.topAnchor.constraint(equalTo: view.bottomAnchor)
        miniBottomConstraint = trackDetailView.bottomAnchor.constraint(equalTo: tabBar.topAnchor)
        miniHeightConstraint = trackDetailView.heightAnchor.constraint(equalToConstant: miniHeight)
        
        maximizedTopConstraint = trackDetailView.topAnchor.constraint(equalTo: view.topAnchor)
        maximizedBottomConstraint = trackDetailView.bottomAnchor.constraint(equalTo: view.bottomAnchor)

        hiddenTopConstraint.isActive = true
        
        trackDetailView.miniTrackView.alpha = 0
        trackDetailView.maximizedStackView.alpha = 0
    }
    
    // MARK: - Setup Tabs
    private func setupViewControllers() { // можно запихнуть в расширение
        searchVC.tabBarDelegate = self
        let searchNav = generateViewController(
            rootViewController: searchVC,
            image: UIImage(named: "search") ?? UIImage(),
            title: "Search"
        )

        let libraryVC = LibraryViewController()
        libraryVC.tabBarDelegate = self
        let libraryNav = generateViewController(
            rootViewController: libraryVC,
            image: UIImage(named: "library") ?? UIImage(),
            title: "Library"
        )
        viewControllers = [searchNav, libraryNav]
    }
    
    // MARK: - Helper
    private func generateViewController(rootViewController: UIViewController, image: UIImage, title: String) -> UIViewController {
        let navigationVC = UINavigationController(rootViewController: rootViewController)
        navigationVC.tabBarItem.image = image
        navigationVC.tabBarItem.title = title
        rootViewController.navigationItem.title = title
        navigationVC.navigationBar.prefersLargeTitles = true
        return navigationVC
    }
}

// MARK: - MainTabBarControllerDelegate
extension MainTabBarController: MainTabBarControllerDelegate {
    func maximizeTrackDetailController(viewModel: SearchViewModel.Cell?) {
        trackDetailView.notifyMaximized()
        
        hiddenTopConstraint.isActive = false
        miniBottomConstraint.isActive = false
        miniHeightConstraint.isActive = false
        
        maximizedTopConstraint.isActive = true
        maximizedBottomConstraint.isActive = true
        
        UIView.animate(
            withDuration: 0.5,
            delay: 0,
            usingSpringWithDamping: 0.7,
            initialSpringVelocity: 1,
            options: .curveEaseOut,
            animations: {
                self.view.layoutIfNeeded()
                self.tabBar.alpha = 0
                self.trackDetailView.miniTrackView.alpha = 0
                self.trackDetailView.maximizedStackView.alpha = 1
            }
        )
        if let trackViewModel = viewModel {
            trackDetailView.set(viewModel: trackViewModel)
        }
    }
    
    func minimizeTrackDetailController() {
        trackDetailView.notifyMinimized()
        
        maximizedTopConstraint.isActive = false
        maximizedBottomConstraint.isActive = false
        
        miniBottomConstraint.isActive = true
        miniHeightConstraint.isActive = true
        
        UIView.animate(
            withDuration: 0.5,
            delay: 0,
            usingSpringWithDamping: 0.7,
            initialSpringVelocity: 1,
            options: .curveEaseOut,
            animations: {
                self.view.layoutIfNeeded()
                self.tabBar.alpha = 1
                self.trackDetailView.miniTrackView.alpha = 1
                self.trackDetailView.maximizedStackView.alpha = 0
            }
        )
    }
    
    func hideTrackDetailController() {
        hiddenTopConstraint.isActive = true
        miniBottomConstraint.isActive = false
        miniHeightConstraint.isActive = false
        
        maximizedTopConstraint.isActive = false
        maximizedBottomConstraint.isActive = false
        
        UIView.animate(withDuration: 0.3, animations: {
                self.view.layoutIfNeeded()
                self.trackDetailView.miniTrackView.alpha = 0
                self.trackDetailView.maximizedStackView.alpha = 0
            }
        )
    }
}
