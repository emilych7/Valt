import SwiftUI

struct ExploreNoteCard: View {
    @EnvironmentObject private var userViewModel: UserViewModel
    let note: ExploreNote
    var span: ExploreGridSpan = .spotlight
    let onSelect: (ExploreNote) -> Void
    let onAuthorTap: (OtherUser) -> Void
    let onFavoriteToggle: (ExploreNote) -> Void
    
    var body: some View {
        Button {
            onSelect(note)
        } label: {
            feedCardContent
                .frame(maxWidth: .infinity, alignment: .topLeading)
                .background(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(Color("CardColor"))
                        .overlay(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .stroke(Color("BubbleColor").opacity(0.25), lineWidth: 1)
                        )
                )
                .contentShape(.contextMenuPreview, RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
        .buttonStyle(.plain)
        .contextMenu {
            Button {
                onSelect(note)
            } label: {
                Label("Read Full Note", systemImage: "doc.text.magnifyingglass")
            }
            
            Button {
                onAuthorTap(note.asOtherUser)
            } label: {
                Label("Visit \(note.authorUsername)", systemImage: "person.crop.circle")
            }
            
            Button {
                UIPasteboard.general.string = "\(note.title)\n\n\(note.content)"
                let generator = UINotificationFeedbackGenerator()
                generator.notificationOccurred(.success)
            } label: {
                Label("Copy Note", systemImage: "doc.on.doc")
            }
            
            Button {
                onFavoriteToggle(note)
            } label: {
                Label(note.isFavorited ? "Favorited" : "Save to Favorites", systemImage: note.isFavorited ? "star.fill" : "star")
            }
            
            Button {
                Task {
                    _ = await userViewModel.toggleRepost(for: note)
                }
            } label: {
                Label(
                    userViewModel.isNoteReposted(originalID: note.id) ? "Remove Repost" : "Repost Note",
                    systemImage: "arrow.2.squarepath"
                )
            }
            
            ShareLink(item: "\(note.title)\n\n\(note.content)\n\n— \(note.authorUsername) on Valt") {
                Label("Share Note", systemImage: "square.and.arrow.up")
            }
        } preview: {
            FullNotePreview(draft: note.asDraft)
        }
    }
    
    private var feedCardContent: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .center,spacing: 10) {
                Button {
                    onAuthorTap(note.asOtherUser)
                } label: {
                    authorAvatar(size: 38)
                }
                .buttonStyle(.plain)
                
                VStack (alignment: .leading) {
                    Button {
                        onAuthorTap(note.asOtherUser)
                    } label: {
                        Text(note.authorUsername)
                            .font(.custom("OpenSans-Bold", size: 14))
                            .foregroundColor(Color("TextColor"))
                            .lineLimit(1)
                    }
                    .buttonStyle(.plain)
                    
                    Text(note.relativeTime)
                        .font(.custom("OpenSans-Regular", size: 13))
                        .foregroundColor(Color("TextColor").opacity(0.75))
                        .lineLimit(1)
                }
                
                Spacer(minLength: 4)
                
                if note.isPrompted {
                    HStack(spacing: 4) {
                        Image("promptsIcon")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 15, height: 15)
                    }
                    .foregroundColor(Color("TextColor"))
                    .padding(.horizontal, 5)
                    .padding(.vertical, 5)
                    .background(Capsule().fill(.purple))
                }
            }
            .padding(.trailing, 3)
            
            VStack(alignment: .leading, spacing: 5) {
                
                if let promptText = note.prompt, !promptText.isEmpty {
                    HStack(spacing: 6) {
                        RoundedRectangle(cornerRadius: 1)
                            .fill(.purple)
                            .frame(width: 2)
                        
                        Text(promptText)
                            .font(.custom("OpenSans-Medium", size: 13))
                            .foregroundColor(Color("TextColor").opacity(0.75))
                            .italic()
                            .lineLimit(2)
                            .multilineTextAlignment(.leading)
                    }
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.vertical, 2)
                }
                
                if !note.title.isEmpty && note.title != "(Untitled)" && !note.content.hasPrefix(note.title) {
                    Text(note.title)
                        .font(.custom("OpenSans-SemiBold", size: 15))
                        .foregroundColor(Color("TextColor"))
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                }
                
                Text(note.content)
                    .font(.custom("OpenSans-Regular", size: 14))
                    .foregroundColor(Color("TextColor"))
                    .lineSpacing(1.0)
                    .lineLimit(6)
                    .multilineTextAlignment(.leading)
                
                actionRow
                    .padding(.top, 5)
            }
            .padding(.horizontal, 5)
        }
        .padding(.horizontal, 10)
        .padding(.top, 15)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    private var actionRow: some View {
        let isReposted = userViewModel.isNoteReposted(originalID: note.id)
        
        return HStack(spacing: 25) {
            Button {
                onFavoriteToggle(note)
            } label: {
                HStack(spacing: 5) {
                    Image(systemName: note.isFavorited ? "star.fill" : "star")
                        .font(.system(size: 14))
                        .foregroundColor(note.isFavorited ? .yellow : Color("TextColor").opacity(0.75))
                    
                    Text("\(note.favoritesCount)")
                        .font(.custom("OpenSans-Regular", size: 13))
                        .foregroundColor(note.isFavorited ? Color(.yellow) : Color("TextColor").opacity(0.75))
                }
                .padding(.vertical, 2)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            
            Button {
                Task {
                    _ = await userViewModel.toggleRepost(for: note)
                }
            } label: {
                Image(systemName: "arrow.2.squarepath")
                    .font(.system(size: 14, weight: isReposted ? .semibold : .regular))
                    .foregroundColor(isReposted ? Color("TextColor") : Color("TextColor").opacity(0.5))
                    .padding(.vertical, 2)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            
            ShareLink(item: "\(note.title)\n\n\(note.content)\n\n— \(note.authorUsername) on Valt") {
                Image(systemName: "square.and.arrow.up")
                    .font(.system(size: 14))
                    .foregroundColor(Color("TextColor").opacity(0.5))
                    .padding(.vertical, 2)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            
            Spacer(minLength: 0)
        }
        .padding(.bottom, 12)
    }
    
    private func authorAvatar(size: CGFloat) -> some View {
        Group {
            if let url = URL(string: note.authorProfileImageURL), !note.authorProfileImageURL.isEmpty {
                AsyncImage(url: url) { phase in
                    if let image = phase.image {
                        image.resizable().aspectRatio(contentMode: .fill)
                    } else {
                        Image(systemName: "person.circle.fill")
                            .resizable()
                            .foregroundColor(Color("TextColor").opacity(0.4))
                    }
                }
            } else {
                Image(systemName: "person.circle.fill")
                    .resizable()
                    .foregroundColor(Color("TextColor").opacity(0.4))
            }
        }
        .frame(width: size, height: size)
        .clipShape(Circle())
    }
}
