import Foundation

enum MoreOption: String, CaseIterable, Identifiable {
    case repost = "Repost"
    case unrepost = "Remove Repost"
    case hide = "Hide"
    case unhide = "Unhide"
    case archive = "Archive"
    case unarchive = "Unarchive"
    case delete = "Delete"

    static let publish = MoreOption.repost
    static let unpublish = MoreOption.unrepost

    var id: String { rawValue }

    var isSystemImage: Bool {
        switch self {
        case .repost, .unrepost:
            return true
        default:
            return false
        }
    }

    var imageName: String {
        switch self {
        case .repost, .unrepost:
            return "arrow.2.squarepath"
        case .hide, .unhide:
            return "hideIcon"
        case .archive, .unarchive:
            return "archiveIcon"
        case .delete:
            return "trashIcon"
        }
    }
}
