//
//  KPMAppFlowRecorder.swift
//  MyAppFlow
//
//  Created by Rana on 29/01/26.
//

import Foundation

/// Records and persists user navigation flows in MSC (Msgenny) format.
///
/// This recorder captures high-level user journeys between modules/screens
/// and writes them to a text file that can be rendered as a sequence diagram
/// using MSCGen / Msgenny tools.
///
/// Responsibilities:
/// - Initializes a new App Flow file on startup.
/// - Records source → destination transitions triggered by user actions.
/// - Serializes writes to avoid file corruption.
/// - Generates valid MSC entities and flow lines.
/// - Provides access to archived App Flow files.
///
/// Output:
/// - Text files stored on disk in Msgenny format.
/// - Files can be visualized using https://mscgen.js.org.
///
/// Notes:
/// - Recording can be globally enabled/disabled.
/// - This class is thread-safe via a serial queue.
/// - Intended for diagnostics, debugging, and flow visualization.
public final class KPMAppFlowRecorder {

    /// Shared singleton instance.
    public static let shared = KPMAppFlowRecorder()

    /// Global flag to enable or disable App Flow recording.
    private static var isEnabled: Bool = true

    /// Manages App Flow file creation and rotation.
    private let flowFileManager: KPMAppFlowFileManager

    /// List of colors used for MSC entities.
    private let colors: [String]

    /// Reserved entity name for network layer flows.
    private let networkLayerEntity = "NetworkLayer"

    /// Serial queue to ensure safe file writes.
    private let serialQueue: DispatchQueue =
        .init(label: "appflow.serial.queue", qos: .utility)

    /// Initializes the recorder and creates a new App Flow file if enabled.
    ///
    /// - Parameters:
    ///   - fileManager: File manager used for App Flow persistence.
    ///   - colors: Color palette used when generating MSC entities.
    init(fileManager: KPMAppFlowFileManager = KPMAppFlowFileManager(),
         colors: [String] = [
            "olive", "orange", "purple", "red", "teal", "violet",
            "blue", "fuchsia", "gray", "indigo", "maroon", "navy", "black"
         ]) {

        self.flowFileManager = fileManager
        self.colors = colors

        guard KPMAppFlowRecorder.isEnabled else { return }

        do {
            try flowFileManager.createNewFileAndRemoveTheOldest()
        } catch {
            // DeviceLog.error(String(format: "Error creating app flow directory: %@", error.localizedDescription))
        }
    }

    /// Records a user flow between two modules.
    ///
    /// - Parameters:
    ///   - source: Module or screen where the flow starts.
    ///   - destination: Module or screen where the flow ends.
    ///   - action: Action that triggered the transition.
    ///
    /// Notes:
    /// - Empty values are rejected.
    /// - Writing is serialized to prevent race conditions.
    public func record(source: String,
                       destination: String,
                       action: String) {

        guard KPMAppFlowRecorder.isEnabled else { return }

        guard source.isNotEmpty,
              destination.isNotEmpty,
              action.isNotEmpty else {
            // DeviceLog.error("Error: Source, Destination or Action is empty.")
            return
        }

        do {
            try serialQueue.sync {
                let text = try self.textToRecord(
                    source: source,
                    destination: destination,
                    action: action
                )
                try self.flowFileManager.writeToFlowFile(text: text)
            }
        } catch {
            // DeviceLog.error(String(format: "Error while recording to file: %@", error.localizedDescription))
        }
    }

    /// Returns all App Flow files currently stored on disk.
    ///
    /// - Returns: List of file URLs, or an empty array if unavailable.
    public func contentsOfFlowDirectory() -> [URL] {
        do {
            return try flowFileManager.contentOfFlowDirectory()
        } catch {
            // DeviceLog.error(String(format: "Error while fetching flow directory's content: %@", error.localizedDescription))
            return []
        }
    }

    /// Enables or disables App Flow recording globally.
    ///
    /// - Parameter flag: `true` to enable, `false` to disable.
    public static func enable(_ flag: Bool) {
        isEnabled = flag
    }
}

extension KPMAppFlowRecorder {

    /// Generates updated MSC content by appending entities and flow lines.
    private func textToRecord(source: String,
                              destination: String,
                              action: String) throws -> String {

        var currentContent =
            try flowFileManager.contentOfLatestFlowFile()

        // Extract existing entities section
        let delimiterIndex =
            currentContent.range(of: "##Entities ends##")!.lowerBound
        let currentEntities =
            currentContent[..<delimiterIndex]

        // Build flow line
        let flow =
            createMSCGenFlow(usingCurrentEntities: currentEntities,
                             forSource: source,
                             destination: destination,
                             andAction: action)

        // Determine entities to add
        let entities =
            entitiesToAdd(usingCurrentEntities: currentEntities,
                          forSource: source,
                          destination: destination,
                          andAction: action)

        // Insert entities
        if let semicolonIndex = currentEntities.firstIndex(of: ";") {
            if !entities.isEmpty {
                if let hashIndex =
                    currentEntities.range(of: "###")?.lowerBound {
                    currentContent.insert(
                        contentsOf: entities + ",\n",
                        at: hashIndex
                    )
                } else {
                    currentContent.insert(
                        contentsOf: ",\n" + entities,
                        at: semicolonIndex
                    )
                }
            }
        } else {
            // First entity insertion
            currentContent.insert(
                contentsOf: entities + ";\n",
                at: delimiterIndex
            )
        }

        // Insert flow before closing brace
        if let endBraceIndex = currentContent.firstIndex(of: "}") {
            currentContent.insert(contentsOf: flow + "\n",
                                  at: endBraceIndex)
        }

        return currentContent
    }

    /// Creates a formatted MSC entity definition.
    private func createMSCGenEntity(forText text: String) -> String {
        let color = colors.randomElement() ?? "black"

        return "\"\(text)\" [label=\"\(text)\", " +
               "color=\"\(color)\", " +
               "line.color=\"\(color)\", " +
               "text.color=\"white\", " +
               "arrow.color=\"\(color)\", " +
               "fill.color=\"\(color)\", " +
               "aline.color=\"\(color)\", " +
               "atext.color=\"\(color)\"]"
    }

    /// Creates a flow line between two entities.
    ///
    /// Uses:
    /// - `=>` for forward flows
    /// - `>>` for backward flows when destination already exists
    private func createMSCGenFlow(usingCurrentEntities currentEntities: String.SubSequence,
                                  forSource source: String,
                                  destination: String,
                                  andAction action: String) -> String {

        let delimiter: String

        if source == destination {
            delimiter = "=>"
        } else if currentEntities.contains(destination) {
            delimiter = ">>"
        } else {
            delimiter = "=>"
        }

        return "\"\(source)\" \(delimiter) \"\(destination)\" " +
               "[label=\"\(action)\"];"
    }

    /// Determines which entities must be added to the MSC diagram.
    private func entitiesToAdd(usingCurrentEntities currentEntities: String.SubSequence,
                               forSource source: String,
                               destination: String,
                               andAction action: String) -> String {

        let sourceEntity = createMSCGenEntity(forText: source)
        let destinationEntity = createMSCGenEntity(forText: destination)
        var entities = ""

        switch (currentEntities.contains(source),
                currentEntities.contains(destination)) {
        case (true, true):
            break
        case (true, false):
            entities = destinationEntity
        case (false, true):
            entities = sourceEntity
        case (false, false):
            entities = source == destination
                ? sourceEntity
                : sourceEntity + ",\n" + destinationEntity
        }

        // Separate network layer visually
        if entities.contains(networkLayerEntity) {
            entities = "###\n" + entities
        }

        return entities
    }
}
