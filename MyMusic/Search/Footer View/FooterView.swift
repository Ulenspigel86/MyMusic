//
//  FooterView.swift
//  MyMusic
//
//  Created by Артем Иванов on 13.07.2025.
//  Copyright © 2025 Артем Иванов. All rights reserved.

import UIKit

class FooterView: UIView {
    
    private var myLabel: UILabel = {
        let configuredLabel = UILabel()
        configuredLabel.font = UIFont.systemFont(ofSize: 14)
        configuredLabel.textAlignment = .center
        configuredLabel.translatesAutoresizingMaskIntoConstraints = false
        configuredLabel.textColor = .lightGray
        
        return configuredLabel
    }()
    
    private var loader: UIActivityIndicatorView = {
        let loader = UIActivityIndicatorView()
        loader.translatesAutoresizingMaskIntoConstraints = false
        loader.hidesWhenStopped = true
        
        return loader
    }()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        
        setupElements()
    }
    
    private func setupElements() {
        addSubview(myLabel)
        addSubview(loader)
        
        loader.topAnchor.constraint(equalTo: topAnchor, constant: 8).isActive = true
        loader.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 20).isActive = true
        loader.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -20).isActive = true
        
        myLabel.centerXAnchor.constraint(equalTo: centerXAnchor).isActive = true
        myLabel.topAnchor.constraint(equalTo: loader.bottomAnchor, constant: 8).isActive = true
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func showLoader() {
        loader.startAnimating()
        myLabel.text = "LOADING..."
    }
    
    func hideLoader() {
        loader.stopAnimating()
        myLabel.text = ""
    }
}
   
