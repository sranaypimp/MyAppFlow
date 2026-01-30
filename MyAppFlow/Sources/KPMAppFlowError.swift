//
//  KPMAppFlowError.swift
//  MyAppFlow
//
//  Created by Rana on 29/01/26.
//

import Foundation

/// Errors that can occur while recording or persisting App Flow data.
///
/// This error type represents failures related to
/// file creation and content handling within the
/// KPMAppFlow framework.
enum KPMAppFlowError: Error, LocalizedError, Equatable {

    /// Failed to create or write the default MSC template.
    case mscTemplateCreationFailed

    /// Failed to convert text content into UTF-8 data.
    case textToDataConversionFailed

    /// Human-readable description for each error case.
    var errorDescription: String? {
        switch self {
        case .mscTemplateCreationFailed:
            return "Failure while creating empty mscTemplate"
        case .textToDataConversionFailed:
            return "Failure while converting text to data"
        }
    }
}

