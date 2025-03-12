//
//  VideoAnalyzerError.swift
//  Duoschlecht
//
//  Created by Claude on 09.03.2025.
//

import Foundation

enum VideoAnalyzerError: Error {
    case fileAccessError
    case invalidVideo
    case processingError(String)
    case textRecognitionError(Error)
    case frameExtractionError(Error)
}