import SwiftUI

struct NewsCardView: View {
    let article: NewsArticle
    var isRead: Bool = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            
            if let imageUrl = article.imageUrl {
                AsyncImage(url: imageUrl) { phase in
                    switch phase {
                    case .empty:
                        Rectangle()
                            .fill(Color.gray.opacity(0.2))
                            .frame(height: 160)
                            .overlay(ProgressView())
                    case .success(let image):
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                            .frame(height: 160)
                            .clipped()
                            .opacity(isRead ? 0.6 : 1.0)
                    case .failure:
                        Rectangle()
                            .fill(Color.gray.opacity(0.2))
                            .frame(height: 160)
                            .overlay(Image(systemName: "photo").foregroundColor(.gray))
                    @unknown default:
                        EmptyView()
                    }
                }
            }
            
            VStack(alignment: .leading, spacing: 8) {
                Text(article.source.uppercased())
                    .font(.caption)
                    .fontWeight(.bold)
                    .foregroundColor(isRead ? .gray : .blue)
                
                Text(article.title)
                    .font(.headline)
                    .foregroundColor(isRead ? .gray : .primary)
                    .lineLimit(3)
                    .fixedSize(horizontal: false, vertical: true)
                
                Text(article.date, style: .date)
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Text(article.excerpt)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .lineLimit(3)
                    .padding(.top, 4)
            }
            .padding()
        }
        .background(Color(UIColor.secondarySystemGroupedBackground))
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(isRead ? 0.0 : 0.05), radius: 8, x: 0, y: 4)
        .opacity(isRead ? 0.7 : 1.0)
    }
}
