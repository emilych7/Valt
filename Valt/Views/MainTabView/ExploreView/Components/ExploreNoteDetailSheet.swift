import SwiftUI

struct ExploreNoteDetailSheet: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject private var bannerManager: BannerManager
    @EnvironmentObject private var userViewModel: UserViewModel
    let note: ExploreNote
    let onAuthorTap: (OtherUser) -> Void
    let onFavoriteToggle: (ExploreNote) -> Void
    
    var body: some View {
        VStack (spacing: 10) {
            HStack(spacing: 10) {
                Button {
                    dismiss()
                    onAuthorTap(note.asOtherUser)
                } label: {
                    HStack(alignment: .center, spacing: 10) {
                        authorAvatar(size: 40)
                        
                        VStack(alignment: .leading) {
                            Text(note.authorUsername)
                                .font(.custom("OpenSans-Bold", size: 15))
                                .foregroundColor(Color("TextColor"))
                                .lineLimit(1)
                            
                            Text(note.relativeTime)
                                .font(.custom("OpenSans-Regular", size: 14))
                                .foregroundColor(Color("TextColor").opacity(0.75))
                                .lineLimit(1)
                        }
                    }
                }
                .buttonStyle(.plain)
                
                Spacer()
                
                Button {
                    dismiss()
                    onAuthorTap(note.asOtherUser)
                } label: {
                    Text("View Profile")
                        .font(.custom("OpenSans-SemiBold", size: 14))
                        .foregroundColor(Color("TextColor"))
                        .lineLimit(1)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(
                            Capsule()
                                .fill(Color("BubbleColor"))
                        )
                }
                .buttonStyle(.plain)
                .layoutPriority(1)
                
                Button {
                    dismiss()
                } label: {
                    ZStack {
                        Ellipse()
                            .frame(width: 32, height: 32)
                            .foregroundColor(Color("ValtRed"))
                        Image("exitIcon")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 25, height: 25)
                    }
                }
                .buttonStyle(.plain)
            }
            .padding(.bottom, 20)
            
            ScrollView {
                VStack(alignment: .leading, spacing: 10) {
                    if let promptText = note.prompt, !promptText.isEmpty {
                        HStack(spacing: 6) {
                            RoundedRectangle(cornerRadius: 1)
                                .fill(.purple)
                                .frame(width: 2)
                            
                            Text(promptText)
                                .font(.custom("OpenSans-Medium", size: 14))
                                .foregroundColor(Color("TextColor").opacity(0.75))
                                .italic()
                                .multilineTextAlignment(.leading)
                        }
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.vertical, 2)
                    }
                    
                    if !note.title.isEmpty && note.title != "(Untitled)" && !note.content.hasPrefix(note.title) {
                        Text(note.title)
                            .font(.custom("OpenSans-SemiBold", size: 16))
                            .foregroundColor(Color("TextColor"))
                            .multilineTextAlignment(.leading)
                    }
                    
                    Text(note.content)
                        .font(.custom("OpenSans-Regular", size: 15))
                        .foregroundColor(Color("TextColor"))
                        .lineSpacing(1.0)
                        .multilineTextAlignment(.leading)
                        .textSelection(.enabled)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 5)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            
            HStack(spacing: 15) {
                Button {
                    onFavoriteToggle(note)
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: note.isFavorited ? "star.fill" : "star")
                            .font(.system(size: 15))
                            .foregroundColor(note.isFavorited ? .yellow : Color("TextColor"))
                        
                        Text("\(note.favoritesCount)")
                            .font(.custom("OpenSans-Medium", size: 14))
                            .foregroundColor(Color("TextColor"))
                    }
                    .padding(.vertical, 6)
                    .padding(.horizontal, 12)
                    .background(Capsule().fill(Color("BubbleColor").opacity(0.75)))
                }
                .buttonStyle(.plain)
                
                Button {
                    Task {
                        let isNowReposted = await userViewModel.toggleRepost(for: note)
                        let generator = UINotificationFeedbackGenerator()
                        generator.notificationOccurred(.success)
                        bannerManager.show(
                            isNowReposted ? "Note reposted to your profile" : "Repost removed",
                            backgroundColor: isNowReposted ? Color("ValtGreen") : Color("RequestButtonColor"),
                            icon: isNowReposted ? "checkmarkIcon" : "trashIcon"
                        )
                    }
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "arrow.2.squarepath")
                            .font(.system(size: 15))
                            .foregroundColor(userViewModel.isNoteReposted(originalID: note.id) ? Color("ValtGreen") : Color("TextColor"))
                        
                        Text(userViewModel.isNoteReposted(originalID: note.id) ? "Reposted" : "Repost")
                            .font(.custom("OpenSans-Medium", size: 14))
                            .foregroundColor(Color("TextColor"))
                    }
                    .padding(.vertical, 6)
                    .padding(.horizontal, 12)
                    .background(Capsule().fill(Color("BubbleColor").opacity(0.75)))
                }
                .buttonStyle(.plain)
                
                ShareLink(
                    item: "\(note.title)\n\n\(note.content)\n\n— \(note.authorUsername) on Valt"
                ) {
                    HStack(spacing: 6) {
                        Image(systemName: "square.and.arrow.up")
                            .font(.system(size: 15))
                        Text("Share")
                            .font(.custom("OpenSans-Medium", size: 14))
                    }
                    .foregroundColor(Color("TextColor"))
                    .padding(.vertical, 6)
                    .padding(.horizontal, 12)
                    .background(Capsule().fill(Color("BubbleColor").opacity(0.75)))
                }
                .buttonStyle(.plain)
                
                Spacer()
            }
            .padding(.top, 10)
            .padding(.horizontal, 5)
            .padding(.bottom, 40)
            .background(Color("CardColor"))
        }
        .padding(.horizontal, 15)
        .padding(.top, 25)
        .background(Color("CardColor").ignoresSafeArea())
        .presentationDetents([.large, .large])
        .presentationDragIndicator(.visible)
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
