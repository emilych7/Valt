import Foundation
import SwiftUI

enum ContentTabViewSelection {
    case explore
    case prompts
    case home
    case profile

    var label: some View {
        switch self {
        case .explore:
            return Label("Explore", image: "searchIcon")
        case .prompts:
            return Label("Prompts", image: "promptsIcon")
        case .home:
            return Label("Create", image: "createIcon")
        case .profile:
            return Label("Profile", image: "profileIcon")
        }
    }

    var index: Int {
        switch self {
        case .explore: return 0
        case .prompts: return 1
        case .home: return 2
        case .profile: return 3
        }
    }

    var previous: ContentTabViewSelection? {
        switch self {
        case .explore:
            return nil
        case .prompts:
            return .explore
        case .home:
            return .prompts
        case .profile:
            return .home
        }
    }
    
    var next: ContentTabViewSelection? {
        switch self {
        case .explore:
            return .prompts
        case .prompts:
            return .home
        case .home:
            return .profile
        case .profile:
            return nil
        }
    }
}

