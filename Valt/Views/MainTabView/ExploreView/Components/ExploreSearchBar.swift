import SwiftUI

struct ExploreSearchBar: View {
    @Binding var searchText: String
    @Binding var isFocused: Bool
    @Binding var searchScope: ExploreSearchScope
    let placeholder: String
    let onSearchChanged: () -> Void
    let onCancel: () -> Void
    
    @FocusState private var fieldFocused: Bool
    
    private var showExit: Bool {
        fieldFocused || !searchText.isEmpty
    }
    
    var body: some View {
        VStack(spacing: 8) {
            HStack(spacing: 5) {
                HStack(spacing: 10) {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(fieldFocused ? Color("TextColor") : Color("TextColor").opacity(0.75))
                    
                    TextField(placeholder, text: $searchText)
                        .focused($fieldFocused)
                        .font(.custom("OpenSans-Regular", size: 15))
                        .foregroundColor(Color("TextColor"))
                        .autocorrectionDisabled(true)
                        .textInputAutocapitalization(.never)
                        .onChange(of: searchText) { _, newValue in
                            if newValue.count > 30 {
                                searchText = String(newValue.prefix(30))
                            }
                            onSearchChanged()
                        }
                    
                    if !searchText.isEmpty {
                        Button {
                            let generator = UIImpactFeedbackGenerator(style: .light)
                            generator.prepare()
                            generator.impactOccurred()
                            searchText = ""
                            onSearchChanged()
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .font(.system(size: 16))
                                .foregroundColor(Color("TextColor").opacity(0.75))
                        }
                        .transition(.scale.combined(with: .opacity))
                    }
                }
                .padding(.horizontal, 16)
                .frame(maxWidth: .infinity)
                .frame(height: 46)
                .background {
                    Capsule(style: .continuous)
                        .fill(Color("TextFieldBackground"))
                        .overlay(
                            Capsule(style: .continuous)
                                .stroke(Color("BubbleColor").opacity(0.25), lineWidth: 1)
                        )
                }
                
                if showExit {
                    Button {
                        let generator = UIImpactFeedbackGenerator(style: .light)
                        generator.prepare()
                        generator.impactOccurred()
                        fieldFocused = false
                        isFocused = false
                        searchText = ""
                        onCancel()
                    } label: {
                        ZStack {
                            Circle()
                                .fill(Color("BubbleColor"))
                                .overlay(
                                    Circle()
                                        .stroke(Color("BubbleColor").opacity(0.25), lineWidth: 1)
                                )
                            Image("exitIcon")
                                .resizable()
                                .renderingMode(.template)
                                .scaledToFit()
                                .frame(width: 22, height: 22)
                                .foregroundColor(Color("TextColor"))
                        }
                        .frame(width: 46, height: 46)
                    }
                    .buttonStyle(.plain)
                    .transition(.scale(scale: 0.65, anchor: .trailing).combined(with: .opacity))
                }
            }
            .animation(.snappy(duration: 0.24, extraBounce: 0.04), value: showExit)
            .animation(.easeOut(duration: 0.15), value: searchText.isEmpty)
        }
        .padding(.horizontal, 20)
        .padding(.top, 5)
        .padding(.bottom, 10)
        .onChange(of: isFocused) { _, newValue in
            fieldFocused = newValue
        }
        .onChange(of: fieldFocused) { _, newValue in
            isFocused = newValue
        }
    }
}
