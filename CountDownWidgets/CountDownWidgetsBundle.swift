//
//  CountDownWidgetsBundle.swift
//  CountDownWidgets
//
//  Created by Dimitris Kern on 22.07.25.
//

import WidgetKit
import SwiftUI

@main
struct CountDownWidgetsBundle: WidgetBundle {
    var body: some Widget {
        DaysWidget()
        CountDownWidgetsControl()
    }
}
