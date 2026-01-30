//
//  KPMAppFlowFileManager.swift
//  MyAppFlow
//
//  Created by Rana on 29/01/26.
//

import Foundation

/// Handles creation, storage, and rotation of App Flow files.
///
/// This class is responsible for:
/// - Creating an App Flow directory inside the app’s Documents folder.
/// - Creating a new timestamped App Flow file.
/// - Initializing new files with a minimal MSC template.
/// - Writing App Flow text into the latest file.
/// - Limiting stored files by removing the oldest file when the archive limit is exceeded.
///
/// Files are stored as `.txt` files under:
/// `Documents/<flowDirectoryName>/`
///
/// Note:
/// - `createNewFileAndRemoveTheOldest()` must be called before writing.
/// - Writing replaces file contents (no append).
/// - This class is not thread-safe.
class KPMAppFlowFileManager {

    /// FileManager used for all filesystem operations.
    private let fileManager: FileManager

    /// Name of the directory where App Flow files are stored.
    private let flowDirectoryName: String

    /// Maximum number of App Flow files to keep.
    private let maximumNumberOfArchiveFiles: Int

    /// URL of the most recently created App Flow file.
    private var latestFlowFileURL: URL = .init(fileURLWithPath: "")

    /// Default MSC template written when a new file is created.
    private let mscTemplate = """
    msc {
    ##Entities ends##
    }
    """.data(using: .utf8)

    /// Initializes the App Flow file manager.
    ///
    /// - Parameters:
    ///   - fileManager: FileManager instance used for file operations.
    ///   - flowDirectoryName: Directory name for storing App Flow files.
    ///   - maximumNumberOfArchiveFiles: Maximum number of files to retain.
    init(fileManager: FileManager = .default,
         flowDirectoryName: String = KPMAppFlowConstants.KPMAppFlow,
         maximumNumberOfArchiveFiles: Int = KPMAppFlowConstants.maximumNumberOfArchiveFiles) {
        self.fileManager = fileManager
        self.flowDirectoryName = flowDirectoryName
        self.maximumNumberOfArchiveFiles = maximumNumberOfArchiveFiles
    }

    /// Creates a new App Flow file and removes the oldest file if the archive limit is exceeded.
    ///
    /// Call this method before writing App Flow content.
    func createNewFileAndRemoveTheOldest() throws {
        try createFlowDirectoryIfNeeded()
        try createNewFlowFile()
        try removeOldestFlowFileIfNeeded()
    }

    /// Writes text to the latest App Flow file.
    ///
    /// - Parameter text: App Flow content to write.
    /// - Throws: `textToDataConversionFailed` if string conversion fails.
    func writeToFlowFile(text: String) throws {
        guard let data = text.data(using: .utf8) else {
            throw KPMAppFlowError.textToDataConversionFailed
        }
        try data.write(to: latestFlowFileURL)
    }

    /// Returns all App Flow files in the directory, sorted.
    func contentOfFlowDirectory() throws -> [URL] {
        try fileManager.contentsOfDirectorySorted(at: flowDirectoryURL(),
                                                  forExtension: "txt")
    }

    /// Returns the contents of the latest App Flow file.
    func contentOfLatestFlowFile() throws -> String {
        try String(contentsOf: latestFlowFileURL, encoding: .utf8)
    }
}

extension KPMAppFlowFileManager {

    /// Returns the app’s Documents directory URL.
    private func documentDirectoryURL() throws -> URL {
        try fileManager.url(for: .documentDirectory,
                            in: .userDomainMask,
                            appropriateFor: nil,
                            create: true)
    }

    /// Returns the App Flow directory URL.
    private func flowDirectoryURL() throws -> URL {
        try documentDirectoryURL()
            .appendingPathComponent(flowDirectoryName)
    }

    /// Creates the App Flow directory if it does not already exist.
    private func createFlowDirectoryIfNeeded() throws {
        let directoryURL = try flowDirectoryURL()
        guard !fileManager.isReachableItem(at: directoryURL) else { return }
        try fileManager.createDirectory(at: directoryURL,
                                        withIntermediateDirectories: false)
    }

    /// Creates a new timestamped App Flow file and writes the MSC template.
    private func createNewFlowFile() throws {
        let currentDateString = Date().string(withFormat: "MMMM-dd-hh-mm",
                                              locale: .current)
        let fileName = "\(KPMAppFlowConstants.KPMAppFlow)-\(currentDateString)"

        let fileURL = try flowDirectoryURL()
            .appendingPathComponent(fileName)
            .appendingPathExtension("txt")

        if fileManager.createFile(atPath: fileURL.path, contents: nil) {
            guard let template = mscTemplate else {
                throw KPMAppFlowError.mscTemplateCreationFailed
            }
            try template.write(to: fileURL)
            latestFlowFileURL = fileURL
        }
    }

    /// Removes the oldest App Flow file if the archive limit is exceeded.
    private func removeOldestFlowFileIfNeeded() throws {
        let directoryPath = try flowDirectoryURL().path
        let files = try fileManager.contentsOfDirectory(atPath: directoryPath)

        guard files.count > maximumNumberOfArchiveFiles else { return }

        var oldestDate = Date()
        var oldestFilePath = ""

        try files.forEach { file in
            let path = try flowDirectoryURL()
                .appendingPathComponent(file)
                .path

            if let createdAt = try fileManager
                .attributesOfItem(atPath: path)[.creationDate] as? Date,
               createdAt < oldestDate {
                oldestDate = createdAt
                oldestFilePath = path
            }
        }

        try fileManager.removeItem(atPath: oldestFilePath)
    }
}
