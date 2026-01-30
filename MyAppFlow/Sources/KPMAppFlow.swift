//
//  KPMAppFlow.swift
//  MyAppFlow
//
//  Created by Rana on 29/01/26.
//

import Foundation

/// Exposes the current version of the KPMAppFlow framework.
///
/// The version is read from the framework bundle’s
/// `CFBundleShortVersionString` and follows semantic versioning
/// in the form `X.Y.Z` (e.g., `2.1.3`).
///
/// - Returns: The framework version string, or an empty string
///            if the bundle or version cannot be resolved.
public var version: String {
    var version = ""

    if let bundle = Bundle(identifier: "org.kp.m.KPMAppFlow"),
       let infoDictionary = bundle.infoDictionary,
       let shortVersion = infoDictionary["CFBundleShortVersionString"],
       let shortVersionString = shortVersion as? String {
        version = shortVersionString
    }

    return version
}

