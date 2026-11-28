import Foundation

struct Draft: Identifiable, Codable, Equatable {
    var id: String
    var userID: String
    var title: String
    var content: String
    var timestamp: Date
    var isFavorited: Bool
    var isHidden: Bool
    var isArchived: Bool
    var isPublished: Bool
    var prompt: String?
    var isPrompted: Bool
    var isReposted: Bool = false
    var repostedFromUsername: String? = nil
    var originalNoteID: String? = nil
    
    init(
        id: String,
        userID: String,
        title: String,
        content: String,
        timestamp: Date,
        isFavorited: Bool,
        isHidden: Bool,
        isArchived: Bool,
        isPublished: Bool,
        prompt: String? = nil,
        isPrompted: Bool = false,
        isReposted: Bool = false,
        repostedFromUsername: String? = nil,
        originalNoteID: String? = nil
    ) {
        self.id = id
        self.userID = userID
        self.title = title
        self.content = content
        self.timestamp = timestamp
        self.isFavorited = isFavorited
        self.isHidden = isHidden
        self.isArchived = isArchived
        self.isPublished = isPublished
        self.prompt = prompt
        self.isPrompted = isPrompted
        self.isReposted = isReposted
        self.repostedFromUsername = repostedFromUsername
        self.originalNoteID = originalNoteID
    }
    
    init(
        id: String,
        userID: String,
        title: String,
        content: String,
        timestamp: Date,
        isFavorited: Bool,
        isHidden: Bool,
        isArchived: Bool,
        isPublished: Bool,
        isReposted: Bool,
        repostedFromUsername: String? = nil,
        originalNoteID: String? = nil,
        prompt: String? = nil,
        isPrompted: Bool = false
    ) {
        self.id = id
        self.userID = userID
        self.title = title
        self.content = content
        self.timestamp = timestamp
        self.isFavorited = isFavorited
        self.isHidden = isHidden
        self.isArchived = isArchived
        self.isPublished = isPublished
        self.prompt = prompt
        self.isPrompted = isPrompted
        self.isReposted = isReposted
        self.repostedFromUsername = repostedFromUsername
        self.originalNoteID = originalNoteID
    }
    
    // Allows updating a field by name
    mutating func updateField(key: String, value: Any) {
        switch key {
        case "title":
            self.title = value as? String ?? self.title
        case "content":
            self.content = value as? String ?? self.content
        case "timestamp":
            if let date = value as? Date {
                self.timestamp = date
            }
        case "isFavorited":
            self.isFavorited = value as? Bool ?? self.isFavorited
        case "isHidden":
            self.isHidden = value as? Bool ?? self.isHidden
        case "isArchived":
            self.isArchived = value as? Bool ?? self.isArchived
        case "isPublished":
            self.isPublished = value as? Bool ?? self.isPublished
        case "isReposted":
            self.isReposted = value as? Bool ?? self.isReposted
        case "repostedFromUsername":
            self.repostedFromUsername = value as? String
        case "originalNoteID":
            self.originalNoteID = value as? String
        case "prompt":
            self.prompt = value as? String
        case "isPrompted":
            self.isPrompted = value as? Bool ?? self.isPrompted
        default:
            break
        }
    }
}
