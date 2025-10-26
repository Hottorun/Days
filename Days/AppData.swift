//
//  AppData.swift
//  Days
//
//  Created by Dimitris Kern on 18.07.25.
//

import Foundation
import SwiftData
import SwiftUI

extension Color {
    var toHex: String? {
        guard let components = UIColor(self).cgColor.components, components.count >= 3 else { return nil }
        let r = Float(components[0])
        let g = Float(components[1])
        let b = Float(components[2])
        return String(format: "#%02lX%02lX%02lX", lroundf(r * 255), lroundf(g * 255), lroundf(b * 255))
    }

    init?(hex: String) {
        let r, g, b: CGFloat
        let hexString = hex.trimmingCharacters(in: .whitespacesAndNewlines).replacingOccurrences(of: "#", with: "")
        guard hexString.count == 6, let hexNumber = UInt64(hexString, radix: 16) else { return nil }
        r = CGFloat((hexNumber & 0xFF0000) >> 16) / 255
        g = CGFloat((hexNumber & 0x00FF00) >> 8) / 255
        b = CGFloat(hexNumber & 0x0000FF) / 255
        self.init(.sRGB, red: r, green: g, blue: b, opacity: 1.0)
    }
}

@Model
class CountdownEvent {
    var name: String
    var notes: String
    var start: Date
    var end: Date
    var widgetColor: String
    var textColor: String
    var progressColor: String
    var isCompleted: Bool = false
    private var totalTime: DateInterval
    
    var displayWidgetColor: Color {
            Color(hex: widgetColor) ?? .blue
        }

        var displayTextColor: Color {
            Color(hex: textColor) ?? .white
        }

        var displayProgressColor: Color {
            Color(hex: progressColor) ?? .purple
        }
    
    init(name: String, notes: String, start: Date, end: Date, widgetColor: String, textColor: String, progressColor: String) {
        self.name = name
        self.notes = notes
        self.start = start
        self.end = end
        self.widgetColor = widgetColor
        self.textColor = textColor
        self.progressColor = progressColor
        
        totalTime = DateInterval(start: start, end: end)
    }
}
