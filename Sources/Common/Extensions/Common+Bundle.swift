//
//  Common+Bundle.swift
//  Common
//
//  Created by Matthew Gallagher on 11/08/2025.
//

import Foundation

extension Bundle {
    public var version: String {
        infoDictionary?["CFBundleShortVersionString"] as? String ?? ""
    }
}
