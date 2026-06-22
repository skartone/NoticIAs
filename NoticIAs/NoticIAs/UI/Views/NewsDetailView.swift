import SwiftUI

struct NewsDetailView: View {
    @StateObject var viewModel: NewsDetailViewModel
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                
                // Título principal
                Text(viewModel.article.title)
                    .font(AppTheme.shared.titleFont())
                    .foregroundColor(AppTheme.shared.textColor())
                
                // Fuente y Fecha
                HStack {
                    Text(viewModel.article.source)
                        .font(.subheadline)
                        .fontWeight(.bold)
                    Spacer()
                    Text(viewModel.article.date, style: .date)
                        .font(.caption)
                }
                .foregroundColor(AppTheme.shared.secondaryTextColor())
                
                // Imagen grande si existe
                if let imageUrl = viewModel.article.imageUrl {
                    AsyncImage(url: imageUrl) { phase in
                        if let image = phase.image {
                            image
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                                .frame(height: 200)
                                .clipped()
                                .cornerRadius(12)
                        } else if phase.error != nil {
                            EmptyView()
                        } else {
                            Rectangle()
                                .fill(Color.gray.opacity(0.2))
                                .frame(height: 200)
                                .overlay(ProgressView())
                                .cornerRadius(12)
                        }
                    }
                }
                
                Divider()
                
                // 1. ZONA DE GEMMA (Primero)
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Image(systemName: "sparkles")
                            .foregroundColor(.purple)
                        Text("Resumen por Gemma IA")
                            .font(.headline)
                            .foregroundColor(AppTheme.shared.textColor())
                    }
                    
                    if viewModel.isAnalyzing {
                        HStack {
                            ProgressView()
                                .padding(.trailing, 8)
                            Text("Analizando localmente...")
                                .font(.subheadline)
                                .foregroundColor(AppTheme.shared.secondaryTextColor())
                        }
                        .padding()
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color.purple.opacity(0.1))
                        .cornerRadius(12)
                    }
                    
                    if !viewModel.summaryStream.isEmpty {
                        Text(viewModel.summaryStream)
                            .font(AppTheme.shared.bodyFont())
                            .foregroundColor(AppTheme.shared.textColor())
                            .lineSpacing(6)
                            .padding()
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(Color.purple.opacity(0.05))
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color.purple.opacity(0.3), lineWidth: 1)
                            )
                            .cornerRadius(12)
                    }
                    
                    if !viewModel.tags.isEmpty {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack {
                                ForEach(viewModel.tags, id: \.self) { tag in
                                    Text(tag)
                                        .font(.caption)
                                        .fontWeight(.bold)
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 5)
                                        .background(Color.purple.opacity(0.15))
                                        .foregroundColor(Color.purple)
                                        .cornerRadius(8)
                                }
                            }
                        }
                    }
                    
                    if let error = viewModel.error {
                        Text(error)
                            .foregroundColor(.red)
                            .font(.caption)
                    }
                }
                .padding(.vertical, 8)
                
                Divider()
                
                // 2. EXTRACTO / NOTA ORIGINAL (Después)
                VStack(alignment: .leading, spacing: 8) {
                    Text("Nota Original")
                        .font(.caption)
                        .fontWeight(.bold)
                        .foregroundColor(AppTheme.shared.secondaryTextColor())
                    
                    Text(viewModel.article.excerpt)
                        .font(AppTheme.shared.bodyFont())
                        .foregroundColor(AppTheme.shared.textColor())
                        .lineSpacing(6)
                        .padding(.vertical, 4)
                    
                    Link("Abrir en navegador", destination: viewModel.article.url)
                        .font(.caption)
                        .foregroundColor(AppTheme.shared.accentColor())
                        .padding(.top, 8)
                }
                
                Spacer(minLength: 40)
            }
            .padding()
        }
        .background(AppTheme.shared.backgroundColor().edgesIgnoringSafeArea(.all))
        .onAppear {
            viewModel.analyzeWithGemma()
        }
    }
}
