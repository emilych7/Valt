import SwiftUI

private enum NewDraftField: Hashable {
    case title
    case content
}

struct NewDraftView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject private var userViewModel: UserViewModel
    @EnvironmentObject private var bannerManager: BannerManager
    @StateObject private var viewModel: HomeViewModel
    @EnvironmentObject var tabManager: TabManager
    @FocusState private var focusedField: NewDraftField?
    var isActive: Bool = false
    
    init(userViewModel: UserViewModel, isActive: Bool = false) {
        _viewModel = StateObject(wrappedValue: HomeViewModel(userViewModel: userViewModel))
        self.isActive = isActive
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 10) {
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
            focusedField = nil
        }
        .onChange(of: isActive) { _, newValue in
            focusedField = nil
            if !newValue {
                tabManager.setTabBarHidden(false)
            }
        }
        .onChange(of: focusedField) { _, newValue in
            withAnimation(.easeInOut(duration: 0.2)) {
                tabManager.setTabBarHidden(newValue != nil)
            }
        }
        .onDisappear {
            tabManager.setTabBarHidden(false)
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
                    Task {
                        saveAndDismiss()
                    }
                }
                .font(.custom("OpenSans-Regular", size: 16))
                .foregroundColor(Color("TextColor"))
                .disabled(!viewModel.hasDraftContent)
            }
        }
    }
    
    private func saveAndDismiss() {
        if viewModel.hasDraftContent {
            viewModel.saveDraftToFirebase()
            focusedField = nil
            dismiss()
            bannerManager.show("Saved Draft!")
        } else {
            bannerManager.show("Nothing to save...")
            focusedField = nil
        }
    }
}
