//
//  Common+Bundle.swift
//  Common
//
//  Created by Matthew Gallagher on 11/08/2025.
//

import Foundation

extension Bundle {
    /// The short version number of the app retireved from the Info plist.
    public var version: String {
        infoDictionary?["CFBundleShortVersionString"] as? String ?? ""
    }
}
