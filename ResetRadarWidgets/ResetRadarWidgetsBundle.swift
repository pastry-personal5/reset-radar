import SwiftUI
import WidgetKit

@main
struct ResetRadarWidgetsBundle: WidgetBundle {
    var body: some Widget {
        AllowanceWidget()
        StandardAllowanceWidget()
        if #available(iOS 16.1, *) {
            ResetLiveActivity()
        }
    }
}
