enum ProfileTab: Hashable {
    case all, favorited, reposted, hidden
    
    static let published = ProfileTab.reposted
}
