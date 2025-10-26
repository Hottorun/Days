import WidgetKit
import SwiftData
import SwiftUI

// Timeline Entry
struct DaysWidgetEntry: TimelineEntry {
    let date: Date
    let event: CountdownEvent?
}

// Timeline Provider
struct DaysWidgetProvider: AppIntentTimelineProvider {
    let modelContainer: ModelContainer
    
    init() {
        do {
            let container = try ModelContainer(
                for: CountdownEvent.self,
                configurations: ModelConfiguration(
                    groupContainer: .identifier("group.functional.Days")
                )
            )
            self.modelContainer = container
        } catch {
            fatalError("Failed to initialize ModelContainer: \(error)")
        }
    }
    
    func placeholder(in context: Context) -> DaysWidgetEntry {
        DaysWidgetEntry(date: Date(), event: nil)
    }
    
    func snapshot(for configuration: DaysWidgetIntent, in context: Context) async -> DaysWidgetEntry {
        let modelContext = await modelContainer.mainContext
        let descriptor = FetchDescriptor<CountdownEvent>(
            predicate: #Predicate { !$0.isCompleted },
            sortBy: [SortDescriptor(\.end)]
        )
        do {
            let events = try modelContext.fetch(descriptor)
            let selectedEvent = events.first { $0.name == configuration.event?.name } ?? events.first
            return DaysWidgetEntry(date: Date(), event: selectedEvent)
        } catch {
            return DaysWidgetEntry(date: Date(), event: nil)
        }
    }
    
    func timeline(for configuration: DaysWidgetIntent, in context: Context) async -> Timeline<DaysWidgetEntry> {
        let modelContext = await modelContainer.mainContext
        let descriptor = FetchDescriptor<CountdownEvent>(
            predicate: #Predicate { !$0.isCompleted },
            sortBy: [SortDescriptor(\.end)]
        )
        
        do {
            let events = try modelContext.fetch(descriptor)
            let selectedEvent = events.first { $0.name == configuration.event?.name } ?? events.first
            let entry = DaysWidgetEntry(date: Date(), event: selectedEvent)
            
            // Refresh every 5 minutes to respect widget refresh limits
            let nextUpdate = Calendar.current.date(byAdding: .minute, value: 5, to: Date())!
            return Timeline(entries: [entry], policy: .after(nextUpdate))
        } catch {
            return Timeline(entries: [DaysWidgetEntry(date: Date(), event: nil)], policy: .after(.now + 300))
        }
    }
}

// Widget View
struct DaysWidgetEntryView: View {
    var entry: DaysWidgetProvider.Entry
    
    var body: some View {
        VStack (alignment: .leading) {
            if let event = entry.event {
                
                    Text(event.name)
                        .fontWeight(.semibold)
                        .font(.title2)
                        .tint(event.displayTextColor)
                    
                    Text(formatCountdown(from: event.end))
                        .font(.headline)
                        .tint(event.displayTextColor)
                    
                    HStack{
                        Spacer()
                        
                        ZStack {
                            Circle()
                                .stroke(.white.opacity(0.2), lineWidth: 10)
                            Circle()
                                .trim(from: 0, to: calculateProgress(start: event.start, end: event.end))
                                .stroke(event.displayProgressColor, style: StrokeStyle(lineWidth: 10, lineCap: .round, lineJoin: .round))
                                .rotationEffect(.degrees(-90))
                        }
                        .frame(width: 50, height:50)
                    }
                    

                   
            } else {
                Text("No Event Selected")
               
                
            }
        }
        .containerBackground(entry.event?.displayWidgetColor ?? .blue, for: .widget)
        .widgetURL(URL(string: "daysapp://event?name=\(entry.event?.name.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? "")"))
    }
}

// Widget Configuration
struct DaysWidget: Widget {
    let kind: String = "DaysWidget"
    
    var body: some WidgetConfiguration {
        AppIntentConfiguration(
            kind: kind,
            intent: DaysWidgetIntent.self,
            provider: DaysWidgetProvider()
        ) { entry in
            DaysWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("Days Countdown")
        .description("Shows a countdown to a selected event.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

// Preview
#Preview(as: .systemSmall) {
    DaysWidget()
} timeline: {
    DaysWidgetEntry(
        date: .now,
        event: CountdownEvent(
            name: "Sample Event",
            notes: "",
            start: .now,
            end: .now + 86400,
            widgetColor: "#0000FF",
            textColor: "#FFFFFF",
            progressColor: "#800080"
        )
    )
}
