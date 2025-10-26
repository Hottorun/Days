//
//  ContentTry.swift
//  Days
//
//  Created by Dimitris Kern on 18.07.25.
//

import SwiftUI
import Foundation
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var model
    @Query private var countdowns: [CountdownEvent]
    
    @State private var isAddingEvent: Bool = false
    @State private var selectedCountdown: CountdownEvent?
    
        
        var body: some View {
                NavigationStack {
                    contentView
                }
                .sheet(isPresented: $isAddingEvent, content:
                        {
                    EventView(name: "", notes: "", start: Date(), end: Date(timeIntervalSinceNow: 86401))
                })
                
        }

            // Extracted main content into a separate view
            private var contentView: some View {
                ZStack(alignment: .bottom) {
                    countdownList
                    addButton
                }
                .navigationTitle("Countdowns")
                .navigationDestination(for: CountdownEvent.self) { countdown in
                    EventView(name: countdown.name, notes: countdown.notes, start: countdown.start, end: countdown.end)
                }
                
                .navigationDestination(isPresented: Binding(
                            get: { selectedCountdown != nil },
                            set: { if !$0 { selectedCountdown = nil } }
                        )) {
                            if let countdown = selectedCountdown {
                                EventView(name: countdown.name, notes: countdown.notes, start: countdown.start, end: countdown.end)
                            }
                        }
                
            }

            // Extracted List view
            private var countdownList: some View {
                List {
                    ForEach(countdowns) { countdown in
                        countdownRow(countdown: countdown)
                    }
                }
            }

            // Extracted row view for each countdown
            private func countdownRow(countdown: CountdownEvent) -> some View {
                HStack {
                    RoundedRectangle(cornerRadius: 5)
                        .frame(width: 20, height: 20)
                        .foregroundStyle(countdown.displayWidgetColor)
                    Text(countdown.name)
                    Spacer()
                    HStack{
                        Text(formatCountdown(from: countdown.end))
                        NavigationLink(value: countdown) {
                        }
                    }
                }
                .padding(8)
                .swipeActions(edge: .trailing) {
                    Button("Delete", systemImage: "trash.fill") {
                        model.delete(countdown)
                        try? model.save()
                    }
                    .tint(.red)
                }
                .swipeActions(edge: .leading) {
                    Button("Edit", systemImage: "pencil") {
                        
                        selectedCountdown = countdown
                    }
                        
                    .tint(.blue)
                }
                    .navigationDestination(for: CountdownEvent.self) { countdown in
                        EventView(name: countdown.name, notes: countdown.notes, start: countdown.start, end: countdown.end)
                    }
            }

            // Extracted Add button
            private var addButton: some View {
                    Button("Add", systemImage: "plus.circle") {
                        isAddingEvent = true
                    }
                    
                    .buttonStyle(.bordered)
                    .buttonBorderShape(.roundedRectangle(radius: 20))
                    .tint(.indigo)
                }
            }
    

#Preview {
    ContentView()
        .modelContainer(for: CountdownEvent.self)
}
