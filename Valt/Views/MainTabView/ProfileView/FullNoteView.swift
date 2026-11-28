import SwiftUI

private enum FullNoteField: Hashable {
    case title
    case content
}

struct FullNoteView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject private var userViewModel: UserViewModel
    @EnvironmentObject private var bannerManager: BannerManager
    @EnvironmentObject var tabManager: TabManager
    
    @StateObject private var viewModel: FullNoteViewModel
    @FocusState private var focusedField: FullNoteField?
    
    init(draft: Draft, userViewModel: UserViewModel) {
        _viewModel = StateObject(wrappedValue: FullNoteViewModel(userViewModel: userViewModel, draft: draft))
    }
    
    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 10) {
                HomeActionButton(icon: "exitIcon", backgroundColor: "ValtRed") {
                    dismiss()
                }
                
                Spacer()
                
                HomeActionButton(icon: viewModel.localIsFavorited ? "Favorite-Active" : "Favorite-Inactive") {
                    Task { await viewModel.toggleFavorite() }
                }
                
                HomeActionButton(icon: "saveIcon") {
                    saveAndDismiss()
                }
                .disabled(!viewModel.isDirty)
                .animation(.spring(response: 0.32, dampingFraction: 0.86), value: viewModel.isDirty)
                
                HomeActionButton(icon: "moreIcon") {
                    withAnimation { viewModel.showMoreOptions.toggle() }
                }
                .popover(isPresented: $viewModel.showMoreOptions) {
                    moreOptionsPopover
                }
            }
            .padding(.horizontal, 25)
            .padding(.vertical, 20)
            
            VStack(alignment: .leading, spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(viewModel.formattedDate)
                        .font(.custom("OpenSans-Regular", size: 14))
                        .foregroundColor(Color("TextColor").opacity(0.5))
                    
                    if let repostedFrom = viewModel.draft.repostedFromUsername, !repostedFrom.isEmpty {
                        HStack(spacing: 4) {
                            Image(systemName: "arrow.2.squarepath")
                                .font(.system(size: 12, weight: .semibold))
                            Text("Reposted from \(repostedFrom)")
                                .font(.custom("OpenSans-SemiBold", size: 13))
                        }
                        .foregroundColor(Color("TextColor").opacity(0.7))
                    }
                    
                    if let promptText = viewModel.draft.prompt, !promptText.isEmpty {
                        Text(promptText)
                            .font(.custom("OpenSans-SemiBold", size: 16))
                            .foregroundColor(Color("TextColor").opacity(0.8))
                    }
                }
                
                TextField("Title", text: $viewModel.editedTitle)
                    .font(.custom("OpenSans-Bold", size: 22))
                    .foregroundColor(Color("TextColor"))
                    .focused($focusedField, equals: .title)
                    .submitLabel(.next)
                    .onSubmit {
                        focusedField = .content
                    }
                
                TextEditor(text: $viewModel.editedContent)
                    .font(.custom("OpenSans-Regular", size: 16))
                    .foregroundColor(Color("TextColor"))
                    .scrollContentBackground(.hidden)
                    .background(Color.clear)
                    .focused($focusedField, equals: .content)
            }
            .padding(.horizontal, 25)

            Spacer()
        }
        .background(Color("CardColor").ignoresSafeArea())
        .navigationBarBackButtonHidden(true)
        .onAppear {
            tabManager.setTabBarHidden(true)
            UIScreenEdgePanGestureRecognizer().isEnabled = true
        }
        .onDisappear {
            tabManager.setTabBarHidden(false)
        }
        .toolbar {
            keyboardToolbarItems
        }
        .alert("Delete Draft?", isPresented: $viewModel.showDeleteConfirmation) {
            Button("Delete", role: .destructive) {
                Task {
                    await viewModel.deleteDraft()
                    dismiss()
                    bannerManager.show("Draft deleted", backgroundColor: Color("ValtRed"), icon: "trashIcon")
                }
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Are you sure you want to permanently delete this draft?")
        }
    }
    
    private var moreOptionsPopover: some View {
        MoreOptionsView(selection: $viewModel.selectedMoreOption, options: viewModel.filteredOptions) { option in
            viewModel.showMoreOptions = false
            
            Task {
                switch option {
                case .repost:
                    await viewModel.updateStatus(field: "isReposted", value: true)
                    await viewModel.updateStatus(field: "isPublished", value: true)
                    viewModel.draft.isReposted = true
                    viewModel.draft.isPublished = true
                    focusedField = nil
                    dismiss()
                    bannerManager.show("Reposted Note!", backgroundColor: Color("ValtGreen"), icon: "checkmarkIcon")
                    
                case .unrepost:
                    await viewModel.updateStatus(field: "isReposted", value: false)
                    await viewModel.updateStatus(field: "isPublished", value: false)
                    viewModel.draft.isReposted = false
                    viewModel.draft.isPublished = false
                    focusedField = nil
                    dismiss()
                    bannerManager.show("Removed Repost", backgroundColor: Color("RequestButtonColor"), icon: "checkmarkIcon")
                    
                case .hide:
                    await viewModel.updateStatus(field: "isHidden", value: true)
                    focusedField = nil
                    dismiss()
                    bannerManager.show("Draft Is Hidden.", backgroundColor: Color("RequestButtonColor"), icon: "Hide-Dark")
                
                case .unhide:
                    await viewModel.updateStatus(field: "isHidden", value: false)
                    focusedField = nil
                    dismiss()
                    bannerManager.show("Draft Is Unhidden.", backgroundColor: Color("RequestButtonColor"), icon: "Hide-Dark")
                
                case .archive:
                    await viewModel.archiveDraft()
                    focusedField = nil
                    dismiss()
                    bannerManager.show("Draft Archived", backgroundColor: Color("RequestButtonColor"), icon: "Publish-Dark")
                
                case .unarchive:
                    await viewModel.updateStatus(field: "isArchived", value: false)
                    focusedField = nil
                    dismiss()
                    bannerManager.show("Draft Unarchived", backgroundColor: Color("RequestButtonColor"), icon: "Publish-Dark")
                    
                case .delete:
                    viewModel.showDeleteConfirmation = true
                }
            }
        }
        .presentationCompactAdaptation(.popover)
    }

    @ToolbarContentBuilder
    private var keyboardToolbarItems: some ToolbarContent {
        ToolbarItemGroup(placement: .keyboard) {
            Button("Clear") {
                viewModel.editedTitle = ""
                viewModel.editedContent = ""
            }
            .foregroundColor(.red)
            Spacer()
            Button { focusedField = nil } label: {
                Image(systemName: "keyboard.chevron.compact.down")
                    .foregroundColor(Color("TextColor"))
            }
            Spacer()
            Button("Save") {
                saveAndDismiss()
            }
            .disabled(!viewModel.isDirty)
            .foregroundColor(Color("TextColor"))
        }
    }
    
    func saveAndDismiss() {
        if viewModel.isDirty {
            Task {
                await viewModel.updateDraft()
            }
            focusedField = nil
            dismiss()
            bannerManager.show("Updated Draft!")
        } else if !viewModel.isDirty {
            bannerManager.show("Nothing to save...")
            focusedField = nil
        }
    }
}
