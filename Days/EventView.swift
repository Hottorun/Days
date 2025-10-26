//
//  EventView.swift
//  Days
//
//  Created by Dimitris Kern on 18.07.25.
//

import SwiftUI
import SwiftData
import WidgetKit


struct EventView: View {
    @Environment(\.modelContext) private var model
    @Environment(\.dismiss) private var dismiss
    @Query private var countdowns: [CountdownEvent]
    
    @State var name: String
    @State var notes: String
    @State var start: Date
    @State var end: Date
    @State var widgetColor: Color = .blue
    @State var textColor: Color = .white
    @State var progressColor: Color = .purple
    
    
    @State private var allDay = true
    @State private var showStart = false
    
    let formatter = DateFormatter()
    
    
    var body: some View {
        
        VStack () {
            
            ZStack {
                RoundedRectangle(cornerRadius: 30)
                    .foregroundStyle(widgetColor)
                
                VStack (alignment: .leading) {
                    Text(name == "" ? "Event Name" : name)
                        .fontWeight(.semibold)
                        .font(.title2)
                        .foregroundStyle(textColor)
                    
                    Text(formatCountdown(from: end))
                        .font(.headline)
                        .foregroundStyle(textColor)
                    
                    HStack{
                        Spacer()
                        
                        ZStack {
                            Circle()
                                .stroke(.white.opacity(0.2), lineWidth: 10)
                            Circle()
                                .trim(from: 0, to: calculateProgress(start: start, end: end))
                                .stroke(progressColor, style: StrokeStyle(lineWidth: 10, lineCap: .round, lineJoin: .round))
                                .rotationEffect(.degrees(-90))
                        }
                        .frame(width: 50, height:50)
                    }
                    
                }
                .padding()
            }.frame(width: 155, height: 155)
                .padding(.bottom)
            
            
            
            TextField("Event Name", text: $name)
                .onSubmit {
                    
                    
                }
                .multilineTextAlignment(.center)
                .padding()
                .disableAutocorrection(true)
                .font(.title2)
                .bold()
            
                .background(
                    RoundedRectangle(cornerRadius: 20)
                        .foregroundStyle(.black.opacity(0.5))
                )
            
            
            
            
            
            
            
            
            VStack{
                
                HStack {
                    Label("", systemImage: "calendar")
                        .labelStyle(IconOnlyLabelStyle())
                        .scaleEffect(1.8)
                        .padding(12)
                        .background(.indigo)
                        .clipShape(RoundedRectangle(cornerRadius: 7))
                    if allDay {
                        DatePicker("End Date", selection: $end, in: start..., displayedComponents: [.date])
                            .datePickerStyle(.automatic)
                            .foregroundColor(.primary) // Dynamic text color
                        
                        
                    } else
                    { DatePicker("End Date", selection: $end ,in: start..., displayedComponents: [.date, .hourAndMinute])
                            .datePickerStyle(.automatic)
                            .foregroundColor(.primary) // Dynamic text color
                        
                    }}
                
                HStack{
                    Label("", systemImage: "sun.and.horizon.circle")
                        .labelStyle(IconOnlyLabelStyle())
                        .scaleEffect(1.8)
                        .padding(12)
                        .background(.indigo)
                        .clipShape(RoundedRectangle(cornerRadius: 7))
                    Toggle(isOn: $allDay, label: {
                        Text("All Day")
                    })
                }
                
                Divider()
                if (showStart == false) {
                    HStack {
                        Text("Start")
                        
                        Text(format(start: start)) // Or end
                        Spacer()
                        Button(action: {
                            showStart=true
                        }) {
                            Text("Change")
                                .foregroundColor(.blue)
                        }
                    }
                }
                else {
                    DatePicker("Start Date", selection: $start, displayedComponents: [.date])
                        .datePickerStyle(.automatic)
                        .foregroundColor(.primary) // Dynamic text color
                }
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .foregroundStyle(.black.opacity(0.5))
            )
            
            
            
            
            HStack{
                Label("", systemImage: "note.text")
                    .labelStyle(IconOnlyLabelStyle())
                    .scaleEffect(1.8)
                    .padding(12)
                    .background(.indigo)
                    .clipShape(RoundedRectangle(cornerRadius: 7))
                
                TextField("Notes", text: $notes)
                    .onSubmit {
                        //
                    }
                
                    .padding()
                    .disableAutocorrection(true)
                    .font(.title2)
                    .bold()
                    .fontDesign(.rounded)
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .foregroundStyle(.black.opacity(0.5))
            )
            
            
            Spacer()
            
            HStack{
                Label("", systemImage: "pencil")
                    .labelStyle(IconOnlyLabelStyle())
                    .scaleEffect(1.8)
                    .padding(12)
                    .background(.indigo)
                    .clipShape(RoundedRectangle(cornerRadius: 7))
                
                Text("Customize")
                Spacer()
                ColorPicker("Widget", selection: $widgetColor)
                    .labelsHidden()
                ColorPicker("Text", selection: $textColor)
                    .labelsHidden()
                ColorPicker("Progress", selection: $progressColor)
                    .labelsHidden()
                
                
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .foregroundStyle(.black.opacity(0.5))
            )
            
            
            Spacer()
            Button(action: {
                do {
                    if(!(name=="")) {
                        let newEvent = CountdownEvent(name: name, notes: notes, start: start, end: end, widgetColor: widgetColor.toHex ?? "#0000FF", textColor: textColor.toHex ?? "#FFFFFF", // White fallback
                                                      progressColor: progressColor.toHex ?? "#800080" // Purple fallback
                        )
                        print(newEvent)
                        model.insert(newEvent)
                        try model.save()
                        print("success")
                        WidgetCenter.shared.reloadAllTimelines()
                        dismiss()
                        // Optionally, add logic to handle successful save (e.g., dismiss view or show confirmation)
                    }
                    
                } catch {
                    // Handle the error appropriately (e.g., show an alert to the user)
                    print("Failed to save event: \(error.localizedDescription)")
                }
            }) {
                Label("Save", systemImage: "checkmark.circle.fill")
            }
            .buttonBorderShape(.roundedRectangle)
            
            
        }
        .padding()
        .navigationBarBackButtonHidden()
        .navigationTitle(Text(name != "" ? "Edit Event" : "New Event"))
    .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button(action: {
                    dismiss()
                }) {
                    Text("Cancel")
                        .foregroundColor(.red)
                }
                
            }
 
        }
    }
    
    func format(start: Date) -> String {
        formatter.dateStyle = .medium
        return formatter.string(from: start)
    }
    
    
}

#Preview {
    EventView(name: "", notes: "", start: Date(), end: Date(timeIntervalSinceNow: 10000000))
}
