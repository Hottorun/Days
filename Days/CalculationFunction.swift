//
//  CalculationFunction.swift
//  Days
//
//  Created by Dimitris Kern on 25.07.25.
//
import SwiftUI


func formatCountdown(from end: Date) -> String {
        let interval = end.timeIntervalSinceNow
        
        // Create a DateComponentsFormatter
        let formatter = DateComponentsFormatter()
        if interval > 86400 {
            formatter.allowedUnits = [.day] // Show only days and hours
        }
        else {
            formatter.allowedUnits = [.hour]
        }
        formatter.unitsStyle = .abbreviated // Use "d", "h" instead of "days", "hours"
        formatter.zeroFormattingBehavior = .dropLeading // Omit leading zero units (e.g., "0d 15h" becomes "15h")
        
        // Handle negative intervals (if end date is in the past)
        guard interval > 0 else { return "Ended" }
        
        return formatter.string(from: interval) ?? "N/A"
    }

func calculateProgress(start: Date, end: Date) -> CGFloat {
    let currentDate = Date()
    // Ensure the current date is within the start and end range
    guard start <= end, currentDate >= start else { return 0.0 }
    
    let totalDuration = end.timeIntervalSince(start) // Total time in seconds
    let elapsedDuration = currentDate.timeIntervalSince(start) // Elapsed time in seconds
    
    // Calculate progress (clamp between 0.0 and 1.0)
    let progress = min(max(elapsedDuration / totalDuration, 0.0), 1.0)
    return CGFloat(progress)
}
