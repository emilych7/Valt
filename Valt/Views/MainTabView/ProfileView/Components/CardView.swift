import SwiftUI

struct CardView: View {
    @ObservedObject var userViewModel: UserViewModel
    let draft: Draft
    @Binding var selectedDraft: Draft?
    @Binding var showNote: Bool

    var body: some View {
        VStack(spacing: 4) {
            ZStack {
                // Background Layer
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color("CardColor"))
                
                // Content Layer
                VStack(spacing: 0) {
                    HStack(spacing: 4) {
                        Spacer()
                        
                        if draft.isPrompted {
                            StatusIcon(name: "promptsIcon", size: 10)
                        }
        
                        if draft.isFavorited {
                            StatusIcon(name: "Favorite-Active", size: 10)
                        }
                        if draft.isReposted || draft.isPublished {
                            StatusIcon(name: "arrow.2.squarepath", isSystem: true, size: 10)
                        }
                        if draft.isHidden {
                            StatusIcon(name: "hideIcon", size: 10)
                        }
                    }
                    .padding([.top, .trailing], 6)
                    
                    VStack(alignment: .leading, spacing: 2) {
                        if !draft.title.isEmpty && draft.title != "(Untitled)" && !draft.content.hasPrefix(draft.title) {
                            Text(draft.title)
                                .font(.custom("OpenSans-Bold", size: 7))
                                .foregroundColor(Color("TextColor"))
                                .lineLimit(1)
                        }
                        
                        Text(draft.content)
                            .font(.custom("OpenSans-Regular", size: 6))
                            .foregroundColor(Color("TextColor"))
                            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                    .padding([.horizontal, .bottom], 6)
                }
                .padding(4)
            }
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .contentShape(.contextMenuPreview, RoundedRectangle(cornerRadius: 12))
            .aspectRatio(0.7, contentMode: .fit)
            .onTapGesture {
                selectedDraft = draft
                showNote = true
            }
            .contextMenu {
                Button {
                    withAnimation(.smooth()) { selectedDraft = draft }
                    showNote = true
                } label: {
                    Label("Open Full Note", image: "editIcon")
                }
                
                Button {
                    Task {
                        await userViewModel.toggleRepost(draft: draft)
                    }
                } label: {
                    Label(
                        (draft.isReposted || draft.isPublished) ? "Remove Repost" : "Repost Note",
                        systemImage: "arrow.2.squarepath"
                    )
                }
                
                Button(role: .destructive) {
                    Task {
                        await userViewModel.deleteDraft(draftID: draft.id)
                    }
                } label: {
                    Label("Delete", image: "trashIcon")
                }
            } preview: {
                FullNotePreview(draft: draft)
            }

            Text(draft.timestamp.formatted(
                .dateTime
                .month(.defaultDigits)
                .day(.defaultDigits)
                .year(.twoDigits)
            ))
            .font(.custom("OpenSans-Regular", size: 13))
            .foregroundColor(Color("TextColor").opacity(0.7))
        }
    }
}

struct StatusIcon: View {
    let name: String
    var isSystem: Bool = false
    let size: CGFloat
    var body: some View {
        if isSystem {
            Image(systemName: name)
                .font(.system(size: size, weight: .semibold))
                .foregroundColor(Color("TextColor"))
                .frame(width: size, height: size)
        } else {
            Image(name)
                .resizable()
                .scaledToFit()
                .frame(width: size, height: size)
        }
    }
}
