import AppIntents
import SwiftData
import SwiftUI

struct DaysWidgetIntent: WidgetConfigurationIntent {
    static var title: LocalizedStringResource = "Select Countdown Event"
    static var description = IntentDescription("Choose a countdown event to display in the widget.")
    
    @Parameter(title: "Event")
    var event: CountdownEventEntity?
    
    init(event: CountdownEventEntity? = nil) {
        self.event = event
    }
    
    init() {}
}

struct CountdownEventEntity: AppEntity {
    let id: String // Use name as the unique identifier
    let name: String
    let end: Date
    let widgetColor: String
    
    static var typeDisplayRepresentation: TypeDisplayRepresentation = "Countdown Event"
    static var defaultQuery = CountdownEventQuery()
    
    var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(title: LocalizedStringResource(stringLiteral: name))
    }
}

struct CountdownEventQuery: EntityQuery {
    func entities(for identifiers: [CountdownEventEntity.ID]) async throws -> [CountdownEventEntity] {
        let modelContainer = try ModelContainer(
            for: CountdownEvent.self,
            configurations: ModelConfiguration(
                groupContainer: .identifier("group.functional.Days")
            )
        )
        let modelContext = await modelContainer.mainContext
        let descriptor = FetchDescriptor<CountdownEvent>(
            predicate: #Predicate { identifiers.contains($0.name) }
        )
        let events = try modelContext.fetch(descriptor)
        return events.map { CountdownEventEntity(id: $0.name, name: $0.name, end: $0.end, widgetColor: $0.widgetColor) }
    }
    
    func suggestedEntities() async throws -> [CountdownEventEntity] {
        let modelContainer = try ModelContainer(
            for: CountdownEvent.self,
            configurations: ModelConfiguration(
                groupContainer: .identifier("group.functional.Days")
            )
        )
        let modelContext = await modelContainer.mainContext
        let descriptor = FetchDescriptor<CountdownEvent>(
            predicate: #Predicate { !$0.isCompleted },
            sortBy: [SortDescriptor(\.end)]
        )
        let events = try modelContext.fetch(descriptor)
        return events.map { CountdownEventEntity(id: $0.name, name: $0.name, end: $0.end, widgetColor: $0.widgetColor) }
    }
    
    func defaultEntity() async throws -> CountdownEventEntity? {
        let modelContainer = try ModelContainer(
            for: CountdownEvent.self,
            configurations: ModelConfiguration(
                groupContainer: .identifier("group.functional.Days")
            )
        )
        let modelContext = await modelContainer.mainContext
        let descriptor = FetchDescriptor<CountdownEvent>(
            predicate: #Predicate { !$0.isCompleted },
            sortBy: [SortDescriptor(\.end)]
        )
        let events = try modelContext.fetch(descriptor)
        return events.first.map { CountdownEventEntity(id: $0.name, name: $0.name, end: $0.end, widgetColor: $0.widgetColor) }
    }
}
