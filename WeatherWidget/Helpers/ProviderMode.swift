import WidgetKit
import SwiftUI

enum ProviderMode {
    case production
    case demo
    case extreme

    func makeProvider() -> any TimelineProvider {
        switch self {
        case .production:
            return Provider()
        case .demo:
            return DemoProvider()
        case .extreme:
            return ExtremeDemoProvider()
        }
    }

    var gradientColors: [Color] {
        switch self {
        case .production:
            return [.blue.opacity(0.6), .cyan.opacity(0.4)]
        case .demo:
            return [.purple.opacity(0.6), .pink.opacity(0.4)]
        case .extreme:
            return [.orange.opacity(0.6), .red.opacity(0.4)]
        }
    }
}
