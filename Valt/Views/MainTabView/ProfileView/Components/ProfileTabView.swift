import SwiftUI

struct ProfileTabView: View {
    @Binding var selectedTab: ProfileTab
    @Namespace private var animation
    
    var body: some View {
        HStack(spacing: 0) {
            tabButton(image: "homeCardsIcon", tab: .all)
            tabButton(image: "favoriteIcon", tab: .favorited)
            tabButton(image: "arrow.2.squarepath", isSystem: true, tab: .reposted)
            tabButton(image: "hideIcon", tab: .hidden)
        }
        .padding(.horizontal, 15)
        .frame(maxWidth: .infinity)
        .background(Color("AppBackgroundColor"))
        .overlay(
            Rectangle()
                .fill(Color("TextColor").opacity(0.1))
                .frame(height: 1),
            alignment: .bottom
        )
    }
    
    @ViewBuilder
    private func tabButton(image: String, isSystem: Bool = false, tab: ProfileTab) -> some View {
        Button {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.75)) {
                selectedTab = tab
            }
        } label: {
            VStack(spacing: 8) {
                if isSystem {
                    Image(systemName: image)
                        .font(.system(size: 18, weight: .medium))
                        .frame(width: 20, height: 20)
                        .foregroundColor(Color("TextColor"))
                        .opacity(selectedTab == tab ? 1.0 : 0.4)
                        .padding(.bottom, 2)
                } else {
                    Image(image)
                        .resizable()
                        .renderingMode(.template)
                        .scaledToFit()
                        .frame(width: 20, height: 20)
                        .foregroundColor(Color("TextColor"))
                        .opacity(selectedTab == tab ? 1.0 : 0.4)
                        .padding(.bottom, 2)
                }
                
                ZStack {
                    Rectangle()
                        .fill(Color.clear)
                        .frame(height: 1)
                    
                    if selectedTab == tab {
                        Rectangle()
                            .fill(Color("TextColor"))
                            .frame(height: 1)
                            .padding(.horizontal, 20)
                            .matchedGeometryEffect(id: "underline", in: animation)
                    }
                }
            }
        }
        .buttonStyle(.plain)
        .frame(maxWidth: .infinity)
    }
}

struct LockedTabPlaceholder: View {
    var action: () -> Void
    
    var body: some View {
        VStack(spacing: 40) {
            Image(systemName: "lock.fill")
                .font(.system(size: 70))
                .foregroundColor(Color("TextColor").opacity(0.5))
            
            Button("Enter PIN") {
                action()
            }
            .padding(.horizontal, 15)
            .padding(.vertical, 10)
            .background(Color("TextColor"))
            .foregroundColor(Color("AppBackgroundColor"))
            .cornerRadius(12)
            .font(.custom("OpenSans-Regular", size: 15))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color("TextFieldBackground").opacity(0.7))
    }
}

#Preview("Profile Tab View") {
    @Previewable @State var selectedTab: ProfileTab = .all
    ProfileTabView(selectedTab: $selectedTab)
        .padding(.vertical)
        .background(Color("AppBackgroundColor"))
}
