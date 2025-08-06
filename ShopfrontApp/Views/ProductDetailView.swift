import SwiftUI

struct ProductDetailView: View {
    let product: Product
    @EnvironmentObject var cartManager: CartManager
    @State private var quantity = 1
    @State private var showingAddedToCart = false
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Product Image
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(.systemGray5))
                    .frame(height: 300)
                    .overlay(
                        Image(systemName: "photo")
                            .font(.system(size: 60))
                            .foregroundColor(.gray)
                    )
                    .padding(.horizontal)
                
                VStack(alignment: .leading, spacing: 16) {
                    // Product Name and Category
                    VStack(alignment: .leading, spacing: 8) {
                        Text(product.name)
                            .font(.largeTitle)
                            .fontWeight(.bold)
                        
                        if let category = product.category {
                            Text(category.name)
                                .font(.subheadline)
                                .foregroundColor(.blue)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 4)
                                .background(Color.blue.opacity(0.1))
                                .cornerRadius(8)
                        }
                    }
                    
                    // Price and Stock
                    HStack {
                        Text(product.formattedPrice)
                            .font(.title)
                            .fontWeight(.semibold)
                            .foregroundColor(.primary)
                        
                        Spacer()
                        
                        VStack(alignment: .trailing) {
                            if product.isInStock {
                                Text("\(product.stockQuantity) in stock")
                                    .font(.subheadline)
                                    .foregroundColor(.green)
                            } else {
                                Text("Out of Stock")
                                    .font(.subheadline)
                                    .foregroundColor(.red)
                            }
                            
                            Text("SKU: \(product.sku)")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                    
                    Divider()
                    
                    // Description
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Description")
                            .font(.headline)
                        
                        Text(product.description)
                            .font(.body)
                            .foregroundColor(.secondary)
                    }
                    
                    Divider()
                    
                    // Quantity Selector and Add to Cart
                    if product.isInStock {
                        VStack(spacing: 16) {
                            HStack {
                                Text("Quantity")
                                    .font(.headline)
                                
                                Spacer()
                                
                                HStack(spacing: 12) {
                                    Button(action: { 
                                        if quantity > 1 { quantity -= 1 }
                                    }) {
                                        Image(systemName: "minus.circle.fill")
                                            .font(.title2)
                                            .foregroundColor(quantity > 1 ? .blue : .gray)
                                    }
                                    .disabled(quantity <= 1)
                                    
                                    Text("\(quantity)")
                                        .font(.headline)
                                        .frame(minWidth: 30)
                                    
                                    Button(action: { 
                                        if quantity < product.stockQuantity {
                                            quantity += 1
                                        }
                                    }) {
                                        Image(systemName: "plus.circle.fill")
                                            .font(.title2)
                                            .foregroundColor(quantity < product.stockQuantity ? .blue : .gray)
                                    }
                                    .disabled(quantity >= product.stockQuantity)
                                }
                            }
                            
                            // Current cart quantity display
                            let currentCartQuantity = cartManager.getQuantity(for: product.id)
                            if currentCartQuantity > 0 {
                                HStack {
                                    Image(systemName: "cart.fill")
                                        .foregroundColor(.blue)
                                    Text("\(currentCartQuantity) already in cart")
                                        .font(.subheadline)
                                        .foregroundColor(.blue)
                                    Spacer()
                                }
                            }
                            
                            Button(action: addToCart) {
                                HStack {
                                    if cartManager.isLoading {
                                        ProgressView()
                                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                            .scaleEffect(0.8)
                                    }
                                    
                                    Image(systemName: "cart.badge.plus")
                                    Text(cartManager.isLoading ? "Adding..." : "Add to Cart")
                                        .fontWeight(.semibold)
                                }
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.green)
                                .foregroundColor(.white)
                                .cornerRadius(12)
                            }
                            .disabled(cartManager.isLoading)
                        }
                    } else {
                        VStack(spacing: 12) {
                            HStack {
                                Image(systemName: "exclamationmark.triangle.fill")
                                    .foregroundColor(.orange)
                                Text("This item is currently out of stock")
                                    .font(.subheadline)
                                    .foregroundColor(.orange)
                                Spacer()
                            }
                            
                            Button("Notify When Available") {
                                // TODO: Implement notification feature
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.gray.opacity(0.2))
                            .foregroundColor(.primary)
                            .cornerRadius(12)
                        }
                    }
                    
                    // Error message
                    if let errorMessage = cartManager.errorMessage, !errorMessage.isEmpty {
                        Text(errorMessage)
                            .foregroundColor(.red)
                            .font(.caption)
                    }
                }
                .padding(.horizontal)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .alert("Added to Cart", isPresented: $showingAddedToCart) {
            Button("Continue Shopping") { }
            Button("View Cart") {
                // This would need to be handled by the parent view
                presentationMode.wrappedValue.dismiss()
            }
        } message: {
            Text("\(quantity) × \(product.name) added to your cart")
        }
    }
    
    private func addToCart() {
        cartManager.addToCart(product: product, quantity: quantity)
        
        // Show success message after a brief delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            if cartManager.errorMessage?.isEmpty ?? true {
                showingAddedToCart = true
                quantity = 1 // Reset quantity
            }
        }
    }
}

#Preview {
    NavigationView {
        ProductDetailView(product: Product(
            id: 1,
            name: "Sample Product",
            description: "This is a sample product description that shows how the product detail view will look with longer text content.",
            price: "$29.99",
            stockQuantity: 10,
            sku: "SAMPLE-001",
            active: true,
            category: Category(id: 1, name: "Electronics", description: nil, active: true)
        ))
    }
    .environmentObject(CartManager())
}
