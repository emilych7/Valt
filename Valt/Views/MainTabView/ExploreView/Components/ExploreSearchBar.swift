import SwiftUI

struct ExploreSearchBar: View {
    @Binding var searchText: String
    @Binding var isFocused: Bool
    @Binding var searchScope: ExploreSearchScope
    let placeholder: String
    let onSearchChanged: () -> Void
    let onCancel: () -> Void
    
    @FocusState private var fieldFocused: Bool
    
    var body: some View {
        VStack(spacing: 8) {
            HStack(spacing: 10) {
                HStack(spacing: 10) {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(fieldFocused ? Color("TextColor") : Color("TextColor").opacity(0.75))
                        .animation(.easeInOut(duration: 0.2), value: fieldFocused)
                    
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
                .frame(height: 46)
                .background(
                    Capsule(style: .continuous)
                        .fill(Color("BubbleColor").opacity(0.50))
                )
                
                if fieldFocused || !searchText.isEmpty {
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
                            Ellipse()
                                .frame(width: 45, height: 45)
                                .foregroundColor(Color("BubbleColor"))
                            Image("exitIcon")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 25, height: 25)
                        }
                    }
                    .transition(.move(edge: .trailing).combined(with: .opacity))
                }
            }
            .animation(.easeInOut, value: fieldFocused)
            .animation(.easeInOut, value: searchText.isEmpty)
            
//            if fieldFocused || !searchText.isEmpty {
//                HStack(spacing: 8) {
//                    ForEach(ExploreSearchScope.allCases) { scope in
//                        Button {
//                            let generator = UIImpactFeedbackGenerator(style: .light)
//                            generator.prepare()
//                            generator.impactOccurred()
//                            withAnimation(.spring(response: 0.28, dampingFraction: 0.8)) {
//                                searchScope = scope
//                            }
//                        } label: {
//                            Text(scope.rawValue)
//                                .font(.custom("OpenSans-SemiBold", size: 13))
//                                .padding(.horizontal, 14)
//                                .padding(.vertical, 6)
//                                .background(
//                                    Capsule()
//                                        .fill(searchScope == scope ? Color("TextColor") : Color("BubbleColor"))
//                                )
//                                .foregroundColor(searchScope == scope ? Color("ReverseTextColor") : Color("TextColor").opacity(0.8))
//                        }
//                        .buttonStyle(.plain)
//                    }
//                    Spacer()
//                }
//                .transition(.opacity.combined(with: .move(edge: .top)))
//                .padding(.top, 2)
//            }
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
