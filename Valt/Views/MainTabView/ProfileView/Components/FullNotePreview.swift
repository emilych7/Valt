import SwiftUI

struct FullNotePreview: View {
    let draft: Draft
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 2) {
                Spacer()
                
                if draft.prompt != "" {
                    StatusIcon(name: "promptsIcon", size: 20)
                }

                if draft.isFavorited {
                    StatusIcon(name: "Favorite-Active", size: 20)
                }
                if draft.isReposted || draft.isPublished {
                    StatusIcon(name: "arrow.2.squarepath", isSystem: true, size: 20)
                }
                if draft.isHidden {
                    StatusIcon(name: "hideIcon", size: 20)
                }
            }
            .padding([.top, .trailing], 6)
            HStack {
                Text(draft.timestamp.formatted(.dateTime.month().day().year()))
                    .font(.caption)
                    .opacity(0.6)
                
                Spacer()
            }
            
            if let repostedFrom = draft.repostedFromUsername, !repostedFrom.isEmpty {
                HStack(spacing: 4) {
                    Image(systemName: "arrow.2.squarepath")
                        .font(.system(size: 11, weight: .semibold))
                    Text("Reposted from \(repostedFrom)")
                        .font(.custom("OpenSans-SemiBold", size: 12))
                }
                .foregroundColor(Color("TextColor").opacity(0.6))
            }
            
            if let promptText = draft.prompt {
                Text(promptText)
                    .font(.custom("OpenSans-SemiBold", size: 15))
                    .foregroundColor(Color("TextColor").opacity(0.7))
            }
            
            if !draft.title.isEmpty && draft.title != "(Untitled)" && !draft.content.hasPrefix(draft.title) {
                Text(draft.title)
                    .font(.custom("OpenSans-Bold", size: 18))
                    .foregroundColor(Color("TextColor"))
            }
            
            Text(draft.content)
                .font(.custom("OpenSans-Regular", size: 14))
            
            Spacer()
        }
        .padding()
        .frame(width: 300, height: 400)
        .background(Color("CardColor"))
    }
}
