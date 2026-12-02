import Foundation
import SwiftUI

enum ExploreSearchScope: String, CaseIterable, Identifiable {
    case all = "All"
    case notes = "Notes"
    case creators = "Creators"
    
    var id: String { rawValue }
}

@MainActor
final class ExploreViewModel: ObservableObject {
    @Published var searchText: String = ""
    @Published var isSearching: Bool = false
    @Published var isLoading: Bool = false
    @Published var isNotesLoading: Bool = true
    @Published var userSuggestions: [OtherUser] = []
    @Published var selectedUser: OtherUser? = nil
    @Published var publishedDraftsForUser: [Draft] = []
    @Published var exploreNotes: [ExploreNote] = []
    @Published var selectedExploreNote: ExploreNote? = nil
    @Published var searchScope: ExploreSearchScope = .all
    
    @Published var isSearchFocused: Bool = false {
        didSet {
            handleFocusChange(isSearchFocused)
        }
    }

    private let repository: DraftRepositoryProtocol
    private var tabManager: TabManager?
    private var searchTask: Task<Void, Never>?

    init(repository: DraftRepositoryProtocol = DraftRepository(), tabManager: TabManager? = nil) {
        self.repository = repository
        self.tabManager = tabManager
        self.exploreNotes = []
        
        Task {
            await loadExploreNotes()
        }
    }
    
    func setup(_ manager: TabManager) {
        self.tabManager = manager
    }

    var filteredExploreNotes: [ExploreNote] {
        var notes = exploreNotes
        
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if !query.isEmpty && (searchScope == .all || searchScope == .notes) {
            notes = notes.filter { note in
                note.title.lowercased().contains(query) ||
                note.content.lowercased().contains(query) ||
                note.authorUsername.lowercased().contains(query) ||
                (note.prompt?.lowercased().contains(query) ?? false)
            }
        }
        
        return notes
    }

    func loadExploreNotes() async {
        isNotesLoading = true
        defer { isNotesLoading = false }
        do {
            let fetched = try await repository.fetchExploreNotes()
            self.exploreNotes = fetched
        } catch {
            self.exploreNotes = []
        }
    }
    
    func refreshExploreNotes() async {
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.prepare()
        generator.impactOccurred()
        
        await loadExploreNotes()
    }
    
    func toggleFavorite(for note: ExploreNote) {
        guard let index = exploreNotes.firstIndex(where: { $0.id == note.id }) else { return }
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.prepare()
        generator.impactOccurred()
        
        exploreNotes[index].isFavorited.toggle()
        if exploreNotes[index].isFavorited {
            exploreNotes[index].favoritesCount += 1
        } else {
            exploreNotes[index].favoritesCount = max(0, exploreNotes[index].favoritesCount - 1)
        }
        
        if selectedExploreNote?.id == note.id {
            selectedExploreNote = exploreNotes[index]
        }
    }

    func onSearchTextChanged() {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        searchTask?.cancel()
        
        if query.isEmpty {
            resetSearch()
            return
        }

        isSearching = true

        searchTask = Task {
            try? await Task.sleep(nanoseconds: 220_000_000)
            guard !Task.isCancelled else { return }
            
            do {
                let users = try await repository.searchUsers(prefix: query, limit: 15)
                
                let suggestions = await withTaskGroup(of: (Int, OtherUser).self) { group in
                    for (index, var user) in users.enumerated() {
                        group.addTask {
                            let url = await self.repository.getProfileImageURL(for: user.id)
                            user.profileImageURL = url
                            return (index, user)
                        }
                    }
                    
                    var indexedResults: [(Int, OtherUser)] = []
                    for await item in group {
                        indexedResults.append(item)
                    }
                    return indexedResults.sorted { $0.0 < $1.0 }.map { $0.1 }
                }
                
                var localMatches: [OtherUser] = []
                for note in self.exploreNotes {
                    let usernameWithoutAt = note.authorUsername.replacingOccurrences(of: "@", with: "")
                    if usernameWithoutAt.lowercased().hasPrefix(query.lowercased()) &&
                       !suggestions.contains(where: { $0.username.lowercased() == usernameWithoutAt.lowercased() }) &&
                       !localMatches.contains(where: { $0.username.lowercased() == usernameWithoutAt.lowercased() }) {
                        localMatches.append(note.asOtherUser)
                    }
                }
                
                if !Task.isCancelled {
                    self.userSuggestions = suggestions + localMatches
                    self.isSearching = false
                }
            } catch {
                self.isSearching = false
                print("Search error: \(error.localizedDescription)")
            }
        }
    }

    func selectUser(_ user: OtherUser) {
        var userWithAvatar = user
        self.selectedUser = userWithAvatar
        self.publishedDraftsForUser = user.publishedDrafts
        self.isLoading = true
        
        Task {
            if userWithAvatar.profileImageURL.isEmpty && !userWithAvatar.id.isEmpty {
                let url = await repository.getProfileImageURL(for: userWithAvatar.id)
                if !url.isEmpty {
                    userWithAvatar.profileImageURL = url
                    self.selectedUser = userWithAvatar
                }
            }
            await loadPublishedDrafts(for: userWithAvatar.username)
            self.isLoading = false
        }
    }

    private func loadPublishedDrafts(for username: String) async {
        let cleanUsername = username.replacingOccurrences(of: "@", with: "")
        do {
            let items = try await repository.fetchPublishedDrafts(forUsername: cleanUsername)
            if !items.isEmpty {
                self.publishedDraftsForUser = items
            } else if let selected = self.selectedUser, !selected.publishedDrafts.isEmpty {
                self.publishedDraftsForUser = selected.publishedDrafts
            } else {
                let authorNotes = exploreNotes.filter {
                    $0.authorUsername.replacingOccurrences(of: "@", with: "").lowercased() == cleanUsername.lowercased()
                }.map { $0.asDraft }
                self.publishedDraftsForUser = authorNotes
            }
        } catch {
            if let selected = self.selectedUser, !selected.publishedDrafts.isEmpty {
                self.publishedDraftsForUser = selected.publishedDrafts
            } else {
                self.publishedDraftsForUser = []
            }
        }
    }

    private func handleFocusChange(_ focused: Bool) {
        Task {
            tabManager?.setTabBarHidden(focused)
        }
    }

    func resetSearch() {
        self.userSuggestions = []
        self.isSearching = false
    }

#if DEBUG
    private init(previewNotes: [ExploreNote], isNotesLoading: Bool) {
        self.repository = DraftRepository()
        self.exploreNotes = previewNotes
        self.isNotesLoading = isNotesLoading
    }

    static var preview: ExploreViewModel {
        ExploreViewModel(previewNotes: ExploreNote.sampleNotes, isNotesLoading: false)
    }

    static var previewLoading: ExploreViewModel {
        ExploreViewModel(previewNotes: [], isNotesLoading: true)
    }
#endif
}
