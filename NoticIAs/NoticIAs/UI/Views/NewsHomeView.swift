import SwiftUI

struct NewsHomeView: View {
    @StateObject private var viewModel = NewsHomeViewModel()
    @AppStorage("themeMode") private var themeModeRaw: Int = 0
    
    var body: some View {
        NavigationView {
            ZStack {
                // Fondo con degradado ligero en lugar de color sólido, respetando el tema
                LinearGradient(
                    gradient: Gradient(colors: [AppTheme.shared.backgroundColor(), AppTheme.shared.cardBackgroundColor()]),
                    startPoint: .top,
                    endPoint: .bottom
                )
                .edgesIgnoringSafeArea(.all)
                
                VStack(spacing: 0) {
                    
                    // Encabezado Personalizado
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Tus NoticIAs")
                                .font(.largeTitle)
                                .fontWeight(.heavy)
                                .foregroundStyle(
                                    LinearGradient(colors: [.blue, AppTheme.shared.accentColor()], startPoint: .leading, endPoint: .trailing)
                                )
                            Text("Resumidas por IA on-device")
                                .font(.subheadline)
                                .foregroundColor(AppTheme.shared.secondaryTextColor())
                        }
                        Spacer()
                        
                        // Selector de Tema
                        Menu {
                            Button(action: { themeModeRaw = 0 }) {
                                Label("Claro", systemImage: "sun.max")
                            }
                            Button(action: { themeModeRaw = 2 }) {
                                Label("Noche", systemImage: "moon.fill")
                            }
                            Button(action: { themeModeRaw = 1 }) {
                                Label("Lectura", systemImage: "book.fill")
                            }
                        } label: {
                            Image(systemName: "paintpalette.fill")
                                .font(.system(size: 24))
                                .foregroundStyle(
                                    LinearGradient(colors: [.purple, .pink], startPoint: .top, endPoint: .bottom)
                                )
                                .padding(8)
                                .background(AppTheme.shared.cardBackgroundColor())
                                .clipShape(Circle())
                        }
                    }
                    .padding(.horizontal)
                    .padding(.top, 10)
                    .padding(.bottom, 16)
                    
                    // Barra de filtros de fuente
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            FilterPill(title: "Todas", isSelected: viewModel.selectedSource == nil) {
                                viewModel.selectedSource = nil
                            }
                            
                            ForEach(viewModel.sources, id: \.0) { source in
                                FilterPill(title: source.0, isSelected: viewModel.selectedSource == source.0) {
                                    viewModel.selectedSource = source.0
                                }
                            }
                        }
                        .padding(.horizontal)
                        .padding(.vertical, 12)
                    }
                    .background(AppTheme.shared.backgroundColor().shadow(color: Color.black.opacity(themeModeRaw == 2 ? 0 : 0.05), radius: 5, y: 3))
                    .zIndex(1) // Para que la sombra pise la lista de noticias
                    
                    if viewModel.isLoading && viewModel.articles.isEmpty {
                        Spacer()
                        VStack(spacing: 16) {
                            ProgressView()
                                .scaleEffect(1.5)
                            Text("Escaneando RSS...")
                                .font(.callout)
                                .foregroundColor(AppTheme.shared.secondaryTextColor())
                        }
                        Spacer()
                    } else {
                        ScrollView {
                            LazyVStack(spacing: 16) {
                                ForEach(viewModel.filteredArticles) { article in
                                    NavigationLink(destination: NewsDetailView(viewModel: NewsDetailViewModel(article: article))) {
                                        NewsCardView(article: article, isRead: viewModel.isRead(article: article))
                                    }
                                    .simultaneousGesture(TapGesture().onEnded {
                                        viewModel.markAsRead(article: article)
                                    })
                                    .buttonStyle(PlainButtonStyle())
                                }
                            }
                            .padding()
                        }
                        .refreshable {
                            await viewModel.fetchAllNews(force: true)
                        }
                    }
                }
            }
            .navigationBarHidden(true)
            .onAppear {
                if viewModel.articles.isEmpty {
                    Task {
                        await viewModel.fetchAllNews()
                    }
                }
            }
        }
        .preferredColorScheme(themeModeRaw == 2 ? .dark : .light)
    }
}

// Componente para los botones de filtro
struct FilterPill: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline)
                .fontWeight(isSelected ? .bold : .medium)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(isSelected ? Color.blue : Color(UIColor.tertiarySystemFill))
                .foregroundColor(isSelected ? .white : .primary)
                .cornerRadius(20)
        }
    }
}
