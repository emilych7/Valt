import SwiftUI

struct OtherUserCardView: View {
    @EnvironmentObject private var viewModel: ExploreViewModel
    @EnvironmentObject private var userViewModel: UserViewModel
    let draft: Draft
    var onTap: (() -> Void)? = nil

    var body: some View {
        Button {
            onTap?()
        } label: {
            VStack(spacing: 4) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color("CardColor"))
                    
                    VStack(spacing: 0) {
                        VStack(alignment: .leading, spacing: 2) {
                            if !draft.title.isEmpty && draft.title != "(Untitled)" && !draft.content.hasPrefix(draft.title) {
                                Text(draft.title)
                                    .font(.custom("OpenSans-Bold", size: 9))
                                    .foregroundColor(Color("TextColor"))
                                    .lineLimit(1)
                            }
                            
                            Text(draft.content)
                                .font(.custom("OpenSans-Regular", size: 8))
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
        .buttonStyle(.plain)
        .contextMenu {
            Button {
                onTap?()
            } label: {
                Label("Read Note", systemImage: "doc.text")
            }
            
            Button {
                Task {
                    await userViewModel.toggleRepost(draft: draft, authorUsername: viewModel.selectedUser?.username)
                }
            } label: {
                Label(
                    userViewModel.isNoteReposted(originalID: draft.id) ? "Remove Repost" : "Repost Note",
                    systemImage: "arrow.2.squarepath"
                )
            }
            
            Button {
                UIPasteboard.general.string = "\(draft.title)\n\n\(draft.content)"
            } label: {
                Label("Copy Note", systemImage: "doc.on.doc")
            }
        } preview: {
            FullNotePreview(draft: draft)
        }
    }
}
