import SwiftUI

private enum PromptedDraftField: Hashable {
    case title
    case content
}

struct NewPromptedDraftView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject private var userViewModel: UserViewModel
    @EnvironmentObject private var bannerManager: BannerManager
    @EnvironmentObject private var viewModel: HomeViewModel
    @EnvironmentObject var tabManager: TabManager
    @FocusState private var focusedField: PromptedDraftField?
    
    let selectedPrompt: String
    
    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 10) {
                HomeActionButton(icon: "exitIcon", backgroundColor: "ValtRed") {
                    viewModel.isPromptSelected = false
                    dismiss()
                    viewModel.draftTitle = ""
                    viewModel.draftText = ""
                }
                
                Spacer()
                
                HomeActionButton(icon: viewModel.isFavorited ? "Favorite-Active" : "Favorite-Inactive") {
                    withAnimation { viewModel.isFavorited.toggle() }
                }
                .disabled(!viewModel.hasDraftContent)
                
                HomeActionButton(icon: "saveIcon") {
                    saveAndDismiss()
                }
                .transition(.scale.combined(with: .opacity))
                .disabled(!viewModel.hasDraftContent)
            }
            .padding(.horizontal, 25)
            .padding(.vertical, 20)
            
            VStack(alignment: .leading, spacing: 14) {
                Text(selectedPrompt)
                    .font(.custom("OpenSans-SemiBold", size: 16))
                    .foregroundColor(Color("TextColor").opacity(0.8))
                    .multilineTextAlignment(.leading)
                
                TextField("Title", text: $viewModel.draftTitle)
                    .font(.custom("OpenSans-Bold", size: 22))
                    .foregroundColor(Color("TextColor"))
                    .focused($focusedField, equals: .title)
                    .submitLabel(.next)
                    .onSubmit {
                        focusedField = .content
                    }
                
                ZStack(alignment: .topLeading) {
                    if viewModel.draftText.isEmpty {
                        Text("Start here")
                            .font(.custom("OpenSans-Regular", size: 16))
                            .foregroundColor(Color("TextColor").opacity(0.5))
                            .padding(.top, 8)
                            .padding(.leading, 5)
                            .allowsHitTesting(false)
                    }
                    
                    TextEditor(text: $viewModel.draftText)
                        .font(.custom("OpenSans-Regular", size: 16))
                        .foregroundColor(Color("TextColor"))
                        .scrollContentBackground(.hidden)
                        .focused($focusedField, equals: .content)
                }
            }
            .padding(.horizontal, 25)
            
            Spacer()
        }
        .background(Color("AppBackgroundColor").ignoresSafeArea())
        .onAppear {
            tabManager.setTabBarHidden(true)
            focusedField = .title
        }
        .onDisappear {
            tabManager.setTabBarHidden(false)
            viewModel.isPromptSelected = false
            focusedField = nil
        }
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Button("Clear") {
                    viewModel.draftTitle = ""
                    viewModel.draftText = ""
                }
                .font(.custom("OpenSans-Regular", size: 16))
                .foregroundColor(.red)
                .disabled(!viewModel.hasDraftContent)
                
                Spacer()
                
                Button {
                    focusedField = nil
                } label: {
                    Image(systemName: "keyboard.chevron.compact.down")
                        .foregroundColor(Color("TextColor"))
                }
                
                Spacer()
                
                Button("Save") {
                    saveAndDismiss()
                }
                .font(.custom("OpenSans-Regular", size: 16))
                .foregroundColor(Color("TextColor"))
                .disabled(!viewModel.hasDraftContent)
            }
        }
    }
    
    func saveAndDismiss() {
        if viewModel.hasDraftContent {
            viewModel.prompt = selectedPrompt
            viewModel.savePromptedDraftToFirebase()
            focusedField = nil
            viewModel.isPromptSelected = false
            dismiss()
            bannerManager.show("Saved Draft!")
        } else {
            bannerManager.show("Nothing to save...")
            focusedField = nil
        }
    }
}
