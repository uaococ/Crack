// SPDX-License-Identifier: GPL-3.0-only
//
//  Brand.swift
//  App name.
//

import Foundation

enum Brand {
    static let name = "Facet"

    static var version: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "0.1.0"
    }
    static var build: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "1"
    }

    /// Upstream compatibility string, kept in one place.
    static let osRange = "iOS 26.0 – 27.3 RC"
}
