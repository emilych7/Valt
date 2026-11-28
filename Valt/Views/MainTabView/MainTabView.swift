import SwiftUI
import UIKit

struct MainTabView: View {
    @EnvironmentObject private var authViewModel: AuthViewModel
    @EnvironmentObject private var tabManager: TabManager
    @EnvironmentObject private var settingsViewModel: SettingsViewModel
    @StateObject private var homeViewModel: HomeViewModel
    @EnvironmentObject private var bannerManager: BannerManager
    @EnvironmentObject private var userViewModel: UserViewModel
    @Environment(\.colorScheme) var colorScheme
    @State private var selection: ContentTabViewSelection = .profile
    @State private var dragOffset: CGFloat = 0.0
    
    init(userViewModel: UserViewModel, selectedDraft: Binding<Draft?>) {
        _homeViewModel = StateObject(wrappedValue: HomeViewModel(userViewModel: userViewModel))
        _selection = State(initialValue: .profile)
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            GeometryReader { geometry in
                let screenWidth = geometry.size.width
                let screenHeight = geometry.size.height
                
                ZStack(alignment: .leading) {
                    HStack(spacing: 0) {
                        ExploreView()
                            .frame(width: screenWidth, height: screenHeight)
                        
                        PromptsView(homeViewModel: homeViewModel)
                            .frame(width: screenWidth, height: screenHeight)
                        
                        NewDraftView(userViewModel: userViewModel, isActive: selection == .home)
                            .frame(width: screenWidth, height: screenHeight)
                        
                        ProfileView(mainTabSelection: $selection)
                            .frame(width: screenWidth, height: screenHeight)
                    }
                    .frame(width: screenWidth * 4, height: screenHeight, alignment: .leading)
                    .offset(x: -CGFloat(selection.index) * screenWidth + dragOffset)
                }
                .frame(width: screenWidth, height: screenHeight, alignment: .leading)
                .clipped()
                .animation(.spring(response: 0.32, dampingFraction: 0.86), value: selection)
                .onScreenEdgeSwipe(
                    canSwipeLeft: selection.next != nil,
                    canSwipeRight: selection.previous != nil,
                    onDragChanged: { offset in
                        dragOffset = offset
                    },
                    onDragEnded: { offset, velocity in
                        handleDragEnded(offset: offset, velocity: velocity, screenWidth: screenWidth)
                    }
                )
            }
            .ignoresSafeArea(edges: .bottom)
            
            if !tabManager.isTabBarHidden {
                CustomTabBar(selection: $selection, userViewModel: userViewModel)
                    .padding(.bottom, 6)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .ignoresSafeArea(.keyboard, edges: .bottom)
        .background(Color("AppBackgroundColor").ignoresSafeArea())
        .onChange(of: selection) { _, _ in
            UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        }
        .environmentObject(tabManager)
        .environmentObject(bannerManager)
        .environmentObject(userViewModel)
        .environmentObject(authViewModel)
        .environmentObject(settingsViewModel)
        .overlay(alignment: .top) {
            if bannerManager.isVisible {
                notificationBanner
                    .padding(.top, 10)
                    .padding(.horizontal, 20)
            }
        }
    }

    private func handleDragEnded(offset: CGFloat, velocity: CGFloat, screenWidth: CGFloat) {
        let threshold = max(50, screenWidth * 0.22)
        
        if let prev = selection.previous, (offset > threshold || velocity > 260) && velocity >= -180 {
            triggerHaptic()
            withAnimation(.spring(response: 0.32, dampingFraction: 0.86)) {
                selection = prev
                dragOffset = 0
            }
        } else if let next = selection.next, (offset < -threshold || velocity < -260) && velocity <= 180 {
            triggerHaptic()
            withAnimation(.spring(response: 0.32, dampingFraction: 0.86)) {
                selection = next
                dragOffset = 0
            }
        } else {
            withAnimation(.spring(response: 0.32, dampingFraction: 0.86)) {
                dragOffset = 0
            }
        }
    }
    
    private func triggerHaptic() {
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.prepare()
        generator.impactOccurred()
    }

    private var notificationBanner: some View {
        HStack(spacing: 8) {
            if let icon = bannerManager.icon {
                Image(icon)
                    .foregroundColor(.white)
            }
            Text(bannerManager.message)
                .foregroundColor(.white)
                .font(.custom("OpenSans-Regular", size: 15))
                .multilineTextAlignment(.leading)
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .background(RoundedRectangle(cornerRadius: 10).fill(bannerManager.backgroundColor))
        .shadow(radius: 2)
        .transition(.move(edge: .top).combined(with: .opacity))
    }
}

struct CustomTabBar: View {
    @Binding var selection: ContentTabViewSelection
    @ObservedObject var userViewModel: UserViewModel
    @Namespace private var tabNamespace
    
    private let iconSize: CGFloat = 19
    private let profileSize: CGFloat = 21

    var body: some View {
        HStack(spacing: 6) {
            tabButton(
                imageName: "searchIcon",
                tab: .explore
            )
            tabButton(
                imageName: "promptsIcon",
                tab: .prompts
            )
            tabButton(
                imageName: "createIcon",
                tab: .home
            )
            profileTabButton
        }
        .padding(.horizontal, 6)
        .padding(.vertical, 4)
        .background {
            Capsule(style: .continuous)
                .fill(.ultraThinMaterial)
                .overlay(
                    Capsule(style: .continuous)
                        .stroke(Color("TextColor").opacity(0.09), lineWidth: 0.8)
                )
                .shadow(
                    color: Color.black.opacity(0.07),
                    radius: 12,
                    x: 0,
                    y: 4
                )
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 25)
    }

    private func tabButton(imageName: String, tab: ContentTabViewSelection) -> some View {
        Button {
            triggerSelection(tab)
        } label: {
            Image(imageName)
                .resizable()
                .renderingMode(.template)
                .aspectRatio(contentMode: .fit)
                .frame(width: iconSize, height: iconSize)
                .scaleEffect(selection == tab ? 1.08 : 1.0)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
                .contentShape(Capsule(style: .continuous))
                .foregroundColor(selection == tab ? Color("TextColor") : Color("TextColor").opacity(0.42))
                .background {
                    if selection == tab {
                        Capsule(style: .continuous)
                            .fill(Color("TextColor").opacity(0.08))
                            .overlay(
                                Capsule(style: .continuous)
                                    .stroke(Color("TextColor").opacity(0.06), lineWidth: 0.5)
                            )
                            .matchedGeometryEffect(id: "activeTabCapsule", in: tabNamespace)
                    }
                }
        }
        .buttonStyle(.plain)
    }

    private var profileTabButton: some View {
        Button {
            triggerSelection(.profile)
        } label: {
            profileIcon
                .scaleEffect(selection == .profile ? 1.08 : 1.0)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
                .contentShape(Capsule(style: .continuous))
                .foregroundColor(selection == .profile ? Color("TextColor") : Color("TextColor").opacity(0.42))
                .background {
                    if selection == .profile {
                        Capsule(style: .continuous)
                            .fill(Color("TextColor").opacity(0.08))
                            .overlay(
                                Capsule(style: .continuous)
                                    .stroke(Color("TextColor").opacity(0.06), lineWidth: 0.5)
                            )
                            .matchedGeometryEffect(id: "activeTabCapsule", in: tabNamespace)
                    }
                }
        }
        .buttonStyle(.plain)
    }

    private func triggerSelection(_ tab: ContentTabViewSelection) {
        if selection != tab {
            let generator = UIImpactFeedbackGenerator(style: .light)
            generator.prepare()
            generator.impactOccurred()
        }
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        withAnimation(.spring(response: 0.32, dampingFraction: 0.8)) {
            selection = tab
        }
    }

    @ViewBuilder
    private var profileIcon: some View {
        switch userViewModel.profileLoadingState {
        case .loading:
            ZStack {
                Circle()
                    .fill(Color("BubbleColor"))
                    .frame(width: profileSize, height: profileSize)
                ProgressView()
                    .scaleEffect(0.5)
                    .tint(Color("ReverseTextColor"))
            }
        case .complete:
            if let image = userViewModel.profileImage?.createTabItemLabelFromImage(selection == .profile) {
                Image(uiImage: image)
                    .resizable()
                    .frame(width: profileSize, height: profileSize)
                    .clipShape(Circle())
                    .overlay(
                        Circle()
                            .stroke(Color("TextColor").opacity(selection == .profile ? 0.7 : 0.2), lineWidth: 0.8)
                    )
            } else {
                defaultProfileIcon
            }
        case .error, .empty:
            defaultProfileIcon
        }
    }

    private var defaultProfileIcon: some View {
        Circle()
            .fill(Color("BubbleColor").opacity(selection == .profile ? 1.0 : 0.45))
            .frame(width: profileSize, height: profileSize)
            .overlay(
                Circle()
                    .stroke(Color("TextColor").opacity(selection == .profile ? 0.6 : 0.15), lineWidth: 0.8)
            )
    }
}
