//
//  KPMAppFlowConstants.swift
//  MyAppFlow
//
//  Created by Rana on 29/01/26.
//

import Foundation

/// Constants used across the KPMAppFlow framework.
///
/// This namespace centralizes fixed values related to
/// App Flow storage and configuration to avoid duplication
/// and hard-coded values.
enum KPMAppFlowConstants {

    /// Name of the App Flow directory created under the app’s Documents folder.
    static let KPMAppFlow: String = "KPMAppFlow"

    /// Maximum number of App Flow files retained on disk.
    ///
    /// When this limit is exceeded, the oldest file is removed.
    static let maximumNumberOfArchiveFiles: Int = 6
}
