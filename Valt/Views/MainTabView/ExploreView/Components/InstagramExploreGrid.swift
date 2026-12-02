import SwiftUI

struct InstagramExploreGrid: View {
    let notes: [ExploreNote]
    let onSelectNote: (ExploreNote) -> Void
    let onAuthorTap: (OtherUser) -> Void
    let onFavoriteToggle: (ExploreNote) -> Void
    let onRefresh: () async -> Void
    
    var body: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                ForEach(notes) { note in
                    ExploreNoteCard(
                        note: note,
                        span: .spotlight,
                        onSelect: onSelectNote,
                        onAuthorTap: onAuthorTap,
                        onFavoriteToggle: onFavoriteToggle
                    )
                }
            }
            .padding(.horizontal, 10)
            .padding(.top, 10)
            .padding(.bottom, 96)
        }
        .scrollIndicators(.hidden)
        .scrollBounceBehavior(.always, axes: .vertical)
        .refreshable {
            await onRefresh()
        }
        .onAppear {
            UIScrollView.appearance().bounces = true
            UIScrollView.appearance().alwaysBounceVertical = true
        }
    }
}
