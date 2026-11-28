import SwiftUI

struct InstagramExploreGrid: View {
    let notes: [ExploreNote]
    let onSelectNote: (ExploreNote) -> Void
    let onAuthorTap: (OtherUser) -> Void
    let onFavoriteToggle: (ExploreNote) -> Void
    let onRefresh: () async -> Void
    
    var body: some View {
        ScrollView {
            LazyVStack(spacing: 14) {
                if !notes.isEmpty {
                    mosaicContent
                }
            }
            .padding(.horizontal, 20)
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
    
    @ViewBuilder
    private var mosaicContent: some View {
        let clusters = buildClusters(from: notes)
        
        ForEach(clusters.indices, id: \.self) { index in
            let cluster = clusters[index]
            
            switch cluster {
            case .noteLeft(let tall, let compactTop, let compactBottom):
                HStack(alignment: .top, spacing: 12) {
                    ExploreNoteCard(
                        note: tall,
                        span: .tall,
                        onSelect: onSelectNote,
                        onAuthorTap: onAuthorTap,
                        onFavoriteToggle: onFavoriteToggle
                    )
                    
                    VStack(spacing: 12) {
                        ExploreNoteCard(
                            note: compactTop,
                            span: .compact,
                            onSelect: onSelectNote,
                            onAuthorTap: onAuthorTap,
                            onFavoriteToggle: onFavoriteToggle
                        )
                        ExploreNoteCard(
                            note: compactBottom,
                            span: .compact,
                            onSelect: onSelectNote,
                            onAuthorTap: onAuthorTap,
                            onFavoriteToggle: onFavoriteToggle
                        )
                    }
                    .frame(maxWidth: .infinity)
                }
                
            case .noteRight(let compactTop, let compactBottom, let tall):
                HStack(alignment: .top, spacing: 12) {
                    VStack(spacing: 12) {
                        ExploreNoteCard(
                            note: compactTop,
                            span: .compact,
                            onSelect: onSelectNote,
                            onAuthorTap: onAuthorTap,
                            onFavoriteToggle: onFavoriteToggle
                        )
                        ExploreNoteCard(
                            note: compactBottom,
                            span: .compact,
                            onSelect: onSelectNote,
                            onAuthorTap: onAuthorTap,
                            onFavoriteToggle: onFavoriteToggle
                        )
                    }
                    .frame(maxWidth: .infinity)
                    
                    ExploreNoteCard(
                        note: tall,
                        span: .tall,
                        onSelect: onSelectNote,
                        onAuthorTap: onAuthorTap,
                        onFavoriteToggle: onFavoriteToggle
                    )
                }
                
            case .spotlight(let note):
                ExploreNoteCard(
                    note: note,
                    span: .spotlight,
                    onSelect: onSelectNote,
                    onAuthorTap: onAuthorTap,
                    onFavoriteToggle: onFavoriteToggle
                )
                
            case .pair(let first, let second):
                HStack(alignment: .top, spacing: 12) {
                    ExploreNoteCard(
                        note: first,
                        span: .standard,
                        onSelect: onSelectNote,
                        onAuthorTap: onAuthorTap,
                        onFavoriteToggle: onFavoriteToggle
                    )
                    ExploreNoteCard(
                        note: second,
                        span: .standard,
                        onSelect: onSelectNote,
                        onAuthorTap: onAuthorTap,
                        onFavoriteToggle: onFavoriteToggle
                    )
                }
                
            case .single(let note):
                ExploreNoteCard(
                    note: note,
                    span: .spotlight,
                    onSelect: onSelectNote,
                    onAuthorTap: onAuthorTap,
                    onFavoriteToggle: onFavoriteToggle
                )
            }
        }
    }
    
    private enum ExploreCluster {
        case noteLeft(tall: ExploreNote, compactTop: ExploreNote, compactBottom: ExploreNote)
        case noteRight(compactTop: ExploreNote, compactBottom: ExploreNote, tall: ExploreNote)
        case spotlight(note: ExploreNote)
        case pair(first: ExploreNote, second: ExploreNote)
        case single(note: ExploreNote)
    }
    
    private func buildClusters(from items: [ExploreNote]) -> [ExploreCluster] {
        var clusters: [ExploreCluster] = []
        var index = 0
        var pattern = 0
        
        while index < items.count {
            let remaining = items.count - index
            
            switch pattern % 4 {
            case 0:
                if remaining >= 3 {
                    clusters.append(.noteLeft(tall: items[index], compactTop: items[index + 1], compactBottom: items[index + 2]))
                    index += 3
                } else if remaining == 2 {
                    clusters.append(.pair(first: items[index], second: items[index + 1]))
                    index += 2
                } else {
                    clusters.append(.single(note: items[index]))
                    index += 1
                }
            case 1:
                clusters.append(.spotlight(note: items[index]))
                index += 1
            case 2:
                if remaining >= 3 {
                    clusters.append(.noteRight(compactTop: items[index], compactBottom: items[index + 1], tall: items[index + 2]))
                    index += 3
                } else if remaining == 2 {
                    clusters.append(.pair(first: items[index], second: items[index + 1]))
                    index += 2
                } else {
                    clusters.append(.single(note: items[index]))
                    index += 1
                }
            case 3:
                if remaining >= 2 {
                    clusters.append(.pair(first: items[index], second: items[index + 1]))
                    index += 2
                } else {
                    clusters.append(.single(note: items[index]))
                    index += 1
                }
            default:
                clusters.append(.single(note: items[index]))
                index += 1
            }
            pattern += 1
        }
        
        return clusters
    }
}
