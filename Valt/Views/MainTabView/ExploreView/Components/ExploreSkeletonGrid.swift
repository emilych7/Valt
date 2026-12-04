import SwiftUI

struct ExploreSkeletonGrid: View {
    var body: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                ForEach(0..<5, id: \.self) { index in
                    skeletonFeedCard(tall: index.isMultiple(of: 2))
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 66)
            .padding(.bottom, 96)
        }
        .scrollIndicators(.hidden)
        .allowsHitTesting(false)
    }
    
    private func skeletonFeedCard(tall: Bool) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Circle()
                .fill(Color.gray.opacity(0.25))
                .frame(width: 38, height: 38)
            
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 8) {
                    RoundedRectangle(cornerRadius: 6)
                        .fill(Color.gray.opacity(0.25))
                        .frame(width: 90, height: 13)
                    
                    RoundedRectangle(cornerRadius: 6)
                        .fill(Color.gray.opacity(0.2))
                        .frame(width: 36, height: 12)
                    
                    Spacer()
                }
                
                RoundedRectangle(cornerRadius: 6)
                    .fill(Color.gray.opacity(0.25))
                    .frame(height: 14)
                    .frame(maxWidth: 200)
                
                RoundedRectangle(cornerRadius: 6)
                    .fill(Color.gray.opacity(0.2))
                    .frame(height: 13)
                
                if tall {
                    RoundedRectangle(cornerRadius: 6)
                        .fill(Color.gray.opacity(0.2))
                        .frame(height: 13)
                    
                    RoundedRectangle(cornerRadius: 6)
                        .fill(Color.gray.opacity(0.2))
                        .frame(height: 13)
                        .frame(maxWidth: 160)
                } else {
                    RoundedRectangle(cornerRadius: 6)
                        .fill(Color.gray.opacity(0.2))
                        .frame(height: 13)
                        .frame(maxWidth: 180)
                }
                
                HStack(spacing: 24) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.gray.opacity(0.2))
                        .frame(width: 34, height: 12)
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.gray.opacity(0.2))
                        .frame(width: 24, height: 12)
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.gray.opacity(0.2))
                        .frame(width: 24, height: 12)
                    Spacer()
                }
                .padding(.top, 4)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color("CardColor"))
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(Color("BubbleColor").opacity(0.25), lineWidth: 1)
                )
        )
        .shimmer()
        .redacted(reason: .placeholder)
    }
}

#Preview {
    ExploreSkeletonGrid()
        .background(Color("AppBackgroundColor"))
}
