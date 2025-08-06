import SwiftUI
import Combine

struct ProductListView: View {
    @EnvironmentObject var apiClient: APIClient
    @EnvironmentObject var cartManager: CartManager
    @State private var products: [Product] = []
    @State private var categories: [Category] = []
    @State private var selectedCategory: Category?
    @State private var isLoading = false
    @State private var errorMessage = ""
    @State private var searchText = ""
    @State private var currentPage = 1
    @State private var hasMorePages = true
    @State private var cancellables = Set<AnyCancellable>()
    
    var filteredProducts: [Product] {
        if searchText.isEmpty {
            return products
        } else {
            return products.filter { product in
                product.name.localizedCaseInsensitiveContains(searchText) ||
                product.description.localizedCaseInsensitiveContains(searchText)
            }
        }
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Category Filter
                if !categories.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            CategoryFilterButton(
                                title: "All",
                                isSelected: selectedCategory == nil
                            ) {
                                selectedCategory = nil
                                loadProducts(reset: true)
                            }
                            
                            ForEach(categories) { category in
                                CategoryFilterButton(
                                    title: category.name,
                                    isSelected: selectedCategory?.id == category.id
                                ) {
                                    selectedCategory = category
                                    loadProducts(reset: true)
                                }
                            }
                        }
                        .padding(.horizontal)
                    }
                    .padding(.vertical, 10)
                    .background(Color(.systemGray6))
                }
                
                // Products List
                if isLoading && products.isEmpty {
                    Spacer()
                    ProgressView("Loading products...")
                    Spacer()
                } else if !errorMessage.isEmpty && products.isEmpty {
                    Spacer()
                    VStack(spacing: 10) {
                        Image(systemName: "exclamationmark.triangle")
                            .font(.largeTitle)
                            .foregroundColor(.orange)
                        
                        Text("Error loading products")
                            .font(.headline)
                        
                        Text(errorMessage)
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                        
                        Button("Retry") {
                            loadProducts(reset: true)
                        }
                        .buttonStyle(.borderedProminent)
                    }
                    .padding()
                    Spacer()
                } else if filteredProducts.isEmpty {
                    Spacer()
                    VStack(spacing: 10) {
                        Image(systemName: "magnifyingglass")
                            .font(.largeTitle)
                            .foregroundColor(.gray)
                        
                        Text("No products found")
                            .font(.headline)
                        
                        if !searchText.isEmpty {
                            Text("Try adjusting your search")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                    Spacer()
                } else {
                    List {
                        ForEach(filteredProducts) { product in
                            NavigationLink(destination: ProductDetailView(product: product)) {
                                ProductRowView(product: product)
                            }
                            .onAppear {
                                // Load more products when reaching the end
                                if product.id == filteredProducts.last?.id && hasMorePages && !isLoading {
                                    loadProducts(reset: false)
                                }
                            }
                        }
                        
                        if isLoading && !products.isEmpty {
                            HStack {
                                Spacer()
                                ProgressView()
                                Spacer()
                            }
                            .padding()
                        }
                    }
                    .listStyle(PlainListStyle())
                    .refreshable {
                        loadProducts(reset: true)
                    }
                }
            }
            .navigationTitle("Products")
            .searchable(text: $searchText, prompt: "Search products...")
            .onAppear {
                if products.isEmpty {
                    loadCategories()
                    loadProducts(reset: true)
                }
            }
        }
    }
    
    private func loadCategories() {
        apiClient.fetchCategories()
            .sink(
                receiveCompletion: { completion in
                    if case .failure(let error) = completion {
                        print("Error loading categories: \(error)")
                    }
                },
                receiveValue: { response in
                    DispatchQueue.main.async {
                        categories = response.categories.filter { $0.active }
                    }
                }
            )
            .store(in: &cancellables)
    }
    
    private func loadProducts(reset: Bool) {
        if reset {
            currentPage = 1
            hasMorePages = true
            if !isLoading {
                products = []
            }
        }
        
        isLoading = true
        errorMessage = ""
        
        apiClient.fetchProducts(page: currentPage, categoryId: selectedCategory?.id)
            .sink(
                receiveCompletion: { completion in
                    DispatchQueue.main.async {
                        isLoading = false
                        if case .failure(let error) = completion {
                            errorMessage = error.localizedDescription
                        }
                    }
                },
                receiveValue: { response in
                    DispatchQueue.main.async {
                        if reset {
                            products = response.products
                        } else {
                            products.append(contentsOf: response.products)
                        }
                        
                        if let pagination = response.pagination {
                            hasMorePages = currentPage < pagination.totalPages
                            currentPage += 1
                        } else {
                            hasMorePages = false
                        }
                    }
                }
            )
            .store(in: &cancellables)
    }
}

struct CategoryFilterButton: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline)
                .fontWeight(isSelected ? .semibold : .regular)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(isSelected ? Color.blue : Color(.systemGray5))
                .foregroundColor(isSelected ? .white : .primary)
                .cornerRadius(20)
        }
    }
}

struct ProductRowView: View {
    let product: Product
    @EnvironmentObject var cartManager: CartManager
    
    var body: some View {
        HStack(spacing: 12) {
            // Product Image Placeholder
            RoundedRectangle(cornerRadius: 8)
                .fill(Color(.systemGray5))
                .frame(width: 80, height: 80)
                .overlay(
                    Image(systemName: "photo")
                        .font(.title2)
                        .foregroundColor(.gray)
                )
            
            // Product Details
            VStack(alignment: .leading, spacing: 4) {
                Text(product.name)
                    .font(.headline)
                    .lineLimit(2)
                
                if let category = product.category {
                    Text(category.name)
                        .font(.caption)
                        .foregroundColor(.blue)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(Color.blue.opacity(0.1))
                        .cornerRadius(4)
                }
                
                Text(product.description)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(2)
                
                HStack {
                    Text(product.formattedPrice)
                        .font(.headline)
                        .foregroundColor(.primary)
                    
                    Spacer()
                    
                    if !product.isInStock {
                        Text("Out of Stock")
                            .font(.caption)
                            .foregroundColor(.red)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 2)
                            .background(Color.red.opacity(0.1))
                            .cornerRadius(4)
                    } else {
                        Text("\(product.stockQuantity) in stock")
                            .font(.caption)
                            .foregroundColor(.green)
                    }
                }
            }
            
            Spacer()
        }
        .padding(.vertical, 8)
    }
}

#Preview {
    ProductListView()
        .environmentObject(APIClient.shared)
        .environmentObject(CartManager())
}
