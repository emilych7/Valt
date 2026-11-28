import SwiftUI

struct PromptsView: View {
    @ObservedObject var homeViewModel: HomeViewModel
    @StateObject private var viewModel = PromptsViewModel()
    @EnvironmentObject private var userViewModel: UserViewModel
    @EnvironmentObject private var bannerManager: BannerManager
    @EnvironmentObject private var tabManager: TabManager
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                headerView
                
                categoryBar
                
                promptsFeed
            }
            .background(Color("AppBackgroundColor").ignoresSafeArea())
            .navigationDestination(isPresented: Binding(
                get: { viewModel.selectedPromptForDraft != nil },
                set: { if !$0 { viewModel.selectedPromptForDraft = nil } }
            )) {
                if let prompt = viewModel.selectedPromptForDraft {
                    NewPromptedDraftView(selectedPrompt: prompt)
                        .environmentObject(userViewModel)
                        .environmentObject(homeViewModel)
                        .environmentObject(bannerManager)
                        .environmentObject(tabManager)
                        .navigationBarBackButtonHidden(true)
                        .toolbar(.hidden, for: .tabBar)
                }
            }
            .onAppear {
                if viewModel.displayedPrompts.isEmpty {
                    viewModel.loadPrompts(aiPrompts: homeViewModel.generatedPrompts)
                }
            }
            .onChange(of: homeViewModel.generatedPrompts) { newPrompts in
                viewModel.loadPrompts(aiPrompts: newPrompts)
            }
        }
    }
    
    private var headerView: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 3) {
                Text("Writing Prompts")
                    .font(.custom("OpenSans-Bold", size: 22))
                    .foregroundColor(Color("TextColor"))
                
                Text("Select a prompt to begin writing")
                    .font(.custom("OpenSans-Regular", size: 13))
                    .foregroundColor(Color("TextColor").opacity(0.55))
            }
            
            Spacer()
            
            Button {
                viewModel.shufflePrompts()
            } label: {
                Image("refreshIcon")
                    .resizable()
                    .renderingMode(.template)
                    .scaledToFit()
                    .frame(width: 17, height: 17)
                    .foregroundColor(Color("TextColor"))
                    .padding(8)
                    .background(
                        Circle()
                            .fill(Color("BubbleColor"))
                    )
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 22)
        .padding(.top, 14)
        .padding(.bottom, 12)
        .background(Color("AppBackgroundColor"))
        .overlay(
            Rectangle()
                .fill(Color("TextColor").opacity(0.08))
                .frame(height: 1),
            alignment: .bottom
        )
    }
    
    private var categoryBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(PromptCategory.allCases) { category in
                    Button {
                        viewModel.selectCategory(category)
                    } label: {
                        Text(category.rawValue)
                            .font(.custom(viewModel.selectedCategory == category ? "OpenSans-SemiBold" : "OpenSans-Regular", size: 13))
                            .foregroundColor(viewModel.selectedCategory == category ? Color("ReverseTextColor") : Color("TextColor"))
                            .padding(.horizontal, 14)
                            .padding(.vertical, 7)
                            .background(
                                Capsule()
                                    .fill(viewModel.selectedCategory == category ? Color("TextColor") : Color("BubbleColor"))
                            )
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 10)
        }
        .background(Color("AppBackgroundColor"))
    }
    
    private var promptsFeed: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                ForEach(viewModel.filteredPrompts) { item in
                    ExplorePromptSuggestionCard(
                        prompt: item.text,
                        style: .fullWidth,
                        onTap: {
                            viewModel.selectedPromptForDraft = item.text
                        }
                    )
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 10)
            .padding(.bottom, 96)
        }
        .scrollIndicators(.hidden)
        .scrollBounceBehavior(.always, axes: .vertical)
        .background(Color("TextFieldBackground").opacity(0.45))
        .refreshable {
            viewModel.shufflePrompts()
        }
    }
}
