import SwiftUI

@MainActor
class FullNoteViewModel: ObservableObject {
    // Dependencies
    private let userViewModel: UserViewModel
    var draft: Draft
    
    // UI State
    @Published var editedTitle: String
    @Published var editedContent: String
    @Published var localIsFavorited: Bool
    @Published var showMoreOptions = false
    @Published var showDeleteConfirmation = false
    @Published var selectedMoreOption: MoreOption? = nil
    
    var isDirty: Bool {
        editedTitle != (draft.title == "(Untitled)" ? "" : draft.title) || editedContent != draft.content
    }
    
    var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM d, yyyy"
        return formatter.string(from: draft.timestamp)
    }
    
    var filteredOptions: [MoreOption] {
        MoreOption.allCases.filter { option in
            let isNoteReposted = draft.isReposted || draft.isPublished
            if option == .repost && isNoteReposted { return false }
            if option == .unrepost && !isNoteReposted { return false }
            
            // Archive/Unarchive
            if option == .archive && draft.isArchived { return false }
            if option == .unarchive && !draft.isArchived { return false }
            
            // Hide/Unhide
            if option == .hide && draft.isHidden { return false }
            if option == .unhide && !draft.isHidden  { return false }
            
            return true
        }
    }
    
    init(userViewModel: UserViewModel, draft: Draft) {
        self.userViewModel = userViewModel
        self.draft = draft
        self.editedTitle = draft.title == "(Untitled)" ? "" : draft.title
        self.editedContent = draft.content
        self.localIsFavorited = draft.isFavorited
    }
    
    func toggleFavorite() async {
        localIsFavorited.toggle()
        await userViewModel.updateDraft(
            draftID: draft.id,
            updatedFields: ["isFavorited": localIsFavorited]
        )
    }
    
    func updateDraft() async {
        guard isDirty else { return }
        
        let trimmedTitle = editedTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        let finalTitle: String
        if !trimmedTitle.isEmpty {
            finalTitle = trimmedTitle
        } else {
            let trimmedContent = editedContent.trimmingCharacters(in: .whitespacesAndNewlines)
            finalTitle = trimmedContent.isEmpty ? "(Untitled)" : String(trimmedContent.prefix(20))
        }
        
        await userViewModel.updateDraft(
            draftID: draft.id,
            updatedFields: [
                "title": finalTitle,
                "content": editedContent,
                "timestamp": Date()
            ]
        )
        self.draft.title = finalTitle
        self.draft.content = editedContent
        self.editedTitle = finalTitle == "(Untitled)" ? "" : finalTitle
    }
    
    func archiveDraft() async {
        let updates: [String: Any] = [
            "isArchived": true,
            "isPublished": false,
            "isReposted": false,
            "isHidden": false
        ]
        print("Archiving draft, and setting isPublished, isReposted and isHidden to false...")
        await userViewModel.updateDraft(draftID: draft.id, updatedFields: updates)
        
        self.draft.isArchived = true
        self.draft.isPublished = false
        self.draft.isReposted = false
        self.draft.isHidden = false
        
        objectWillChange.send()
    }
    
    func updateStatus(field: String, value: Any) async {
        await userViewModel.updateDraft(draftID: draft.id, updatedFields: [field: value])
    }
    
    func deleteDraft() async {
        await userViewModel.deleteDraft(draftID: draft.id)
    }
}
