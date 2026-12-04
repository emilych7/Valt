import SwiftUI

struct ExploreView: View {
    @EnvironmentObject private var tabManager: TabManager
    @EnvironmentObject private var bannerManager: BannerManager
    @EnvironmentObject private var userViewModel: UserViewModel
    
    @StateObject private var viewModel: ExploreViewModel
    @FocusState private var isSearchFocused: Bool
    
    init(homeViewModel: HomeViewModel? = nil, viewModel: ExploreViewModel? = nil) {
        _viewModel = StateObject(wrappedValue: viewModel ?? ExploreViewModel())
    }
    
    var body: some View {
        NavigationStack {
            ZStack(alignment: .top) {
                ZStack {
                    if isSearchingActive {
                        searchResultsView
                            .transition(.opacity)
                    } else if viewModel.isNotesLoading && viewModel.filteredExploreNotes.isEmpty {
                        ExploreSkeletonGrid()
                            .transition(.opacity)
                    } else {
                        InstagramExploreGrid(
                            notes: viewModel.filteredExploreNotes,
                            onSelectNote: { note in
                                viewModel.selectedExploreNote = note
                            },
                            onAuthorTap: { author in
                                viewModel.selectUser(author)
                            },
                            onFavoriteToggle: { note in
                                viewModel.toggleFavorite(for: note)
                            },
                            onRefresh: {
                                await viewModel.refreshExploreNotes()
                            }
                        )
                        .transition(.opacity)
                    }
                }
                .animation(.easeInOut(duration: 0.25), value: viewModel.isNotesLoading)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color("AppBackgroundColor").ignoresSafeArea())
                
                ExploreSearchBar(
                    searchText: $viewModel.searchText,
                    isFocused: $viewModel.isSearchFocused,
                    searchScope: $viewModel.searchScope,
                    placeholder: "Search",
                    onSearchChanged: {
                        viewModel.onSearchTextChanged()
                    },
                    onCancel: {
                        viewModel.resetSearch()
                    }
                )
            }
            .onAppear {
                UIScrollView.appearance().bounces = true
                UIScrollView.appearance().alwaysBounceVertical = true
                viewModel.setup(tabManager)
            }
            .navigationDestination(item: $viewModel.selectedUser) { user in
                OtherUserView()
                    .environmentObject(viewModel)
                    .navigationBarBackButtonHidden(true)
            }
            .sheet(item: $viewModel.selectedExploreNote) { note in
                ExploreNoteDetailSheet(
                    note: note,
                    onAuthorTap: { author in
                        viewModel.selectUser(author)
                    },
                    onFavoriteToggle: { note in
                        viewModel.toggleFavorite(for: note)
                    }
                )
                .environmentObject(bannerManager)
                .environmentObject(userViewModel)
            }
            .animation(.snappy(duration: 0.25), value: viewModel.isSearchFocused)
        }
    }
    
    private var isSearchingActive: Bool {
        viewModel.isSearchFocused || !viewModel.searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
    
    private var searchResultsView: some View {
        let trimmedQuery = viewModel.searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        
        return VStack(spacing: 0) {
            if trimmedQuery.isEmpty {
                Spacer()
            } else if viewModel.isSearching && viewModel.userSuggestions.isEmpty && viewModel.filteredExploreNotes.isEmpty {
                VStack(spacing: 12) {
                    ProgressView()
                        .padding(.top, 120)
                    Text("Searching...")
                        .font(.custom("OpenSans-Regular", size: 13))
                        .foregroundColor(Color("TextColor"))
                    Spacer()
                }
                .frame(maxWidth: .infinity)
            } else if viewModel.userSuggestions.isEmpty && viewModel.filteredExploreNotes.isEmpty && !viewModel.searchText.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 38, weight: .light))
                        .foregroundColor(Color("TextColor").opacity(0.5))
                        .padding(.top, 120)
                    
                    Text("No results for \"\(viewModel.searchText)\"")
                        .font(.custom("OpenSans-SemiBold", size: 16))
                        .foregroundColor(Color("TextColor"))
                    
                    Text("Try searching for another username, note keyword, or topic.")
                        .font(.custom("OpenSans-Regular", size: 13))
                        .foregroundColor(Color("TextColor"))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 40)
                    
                    Spacer()
                }
                .frame(maxWidth: .infinity)
            } else {
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 10) {
                        if (viewModel.searchScope == .all || viewModel.searchScope == .creators) && !viewModel.userSuggestions.isEmpty {
                            VStack(alignment: .leading, spacing: 8) {
                                ForEach(viewModel.userSuggestions) { user in
                                    userSearchCell(user)
                                }
                            }
                        }
                        
                        if (viewModel.searchScope == .all || viewModel.searchScope == .notes) && !viewModel.filteredExploreNotes.isEmpty {
                            VStack(alignment: .leading, spacing: 10) {
                                ForEach(viewModel.filteredExploreNotes) { note in
                                    ExploreNoteCard(
                                        note: note,
                                        span: .spotlight,
                                        onSelect: { note in
                                            viewModel.selectedExploreNote = note
                                        },
                                        onAuthorTap: { author in
                                            viewModel.selectUser(author)
                                        },
                                        onFavoriteToggle: { note in
                                            viewModel.toggleFavorite(for: note)
                                        }
                                    )
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 10)
                    .padding(.top, 60)
                    .padding(.bottom, 70)
                }
                .scrollIndicators(.hidden)
                .scrollBounceBehavior(.always)
                .scrollDismissesKeyboard(.immediately)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func userSearchCell(_ user: OtherUser) -> some View {
        Button {
            viewModel.selectUser(user)
        } label: {
            HStack(spacing: 12) {
                if let url = URL(string: user.profileImageURL), !user.profileImageURL.isEmpty {
                    AsyncImage(url: url) { phase in
                        if let image = phase.image {
                            image.resizable()
                                .aspectRatio(contentMode: .fill)
                        } else {
                            Image(systemName: "person.circle.fill")
                                .foregroundColor(.secondary)
                        }
                    }
                    .frame(width: 38, height: 38)
                    .clipShape(Circle())
                } else {
                    Image(systemName: "person.circle.fill")
                        .resizable()
                        .frame(width: 38, height: 38)
                        .foregroundColor(Color("TextColor").opacity(0.75))
                }
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(user.username)
                        .font(.custom("OpenSans-SemiBold", size: 14))
                        .foregroundColor(Color("TextColor"))
                    
                    Text("Creator")
                        .font(.custom("OpenSans-Regular", size: 13))
                        .foregroundColor(Color("TextColor").opacity(0.75))
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(Color("TextColor").opacity(0.5))
            }
            .padding(.vertical, 8)
            .padding(.horizontal, 12)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

#Preview("Explore Feed") {
    ExploreView(viewModel: .preview)
        .environmentObject(TabManager())
        .environmentObject(BannerManager())
        .environmentObject(UserViewModel.preview)
}

#Preview("Explore Loading") {
    ExploreView(viewModel: .previewLoading)
        .environmentObject(TabManager())
        .environmentObject(BannerManager())
        .environmentObject(UserViewModel.preview)
}

