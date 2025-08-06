import SwiftUI

struct CartView: View {
    @EnvironmentObject var cartManager: CartManager
    @EnvironmentObject var apiClient: APIClient
    @State private var showingCheckout = false
    @State private var showingClearConfirmation = false
    
    var body: some View {
        NavigationView {
            VStack {
                if cartManager.isLoading && cartManager.cart == nil {
                    Spacer()
                    ProgressView("Loading cart...")
                    Spacer()
                } else if cartManager.isEmpty {
                    EmptyCartView()
                } else {
                    CartContentView(
                        showingCheckout: $showingCheckout,
                        showingClearConfirmation: $showingClearConfirmation
                    )
                }
            }
            .navigationTitle("Cart")
            .toolbar {
                if !cartManager.isEmpty {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button("Clear") {
                            showingClearConfirmation = true
                        }
                        .foregroundColor(.red)
                    }
                }
            }
            .alert("Clear Cart", isPresented: $showingClearConfirmation) {
                Button("Cancel", role: .cancel) { }
                Button("Clear", role: .destructive) {
                    cartManager.clearCart()
                }
            } message: {
                Text("Are you sure you want to remove all items from your cart?")
            }
            .sheet(isPresented: $showingCheckout) {
                CheckoutView()
            }
            .onAppear {
                cartManager.loadCart()
            }
        }
    }
}

struct EmptyCartView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "cart")
                .font(.system(size: 80))
                .foregroundColor(.gray)
            
            Text("Your cart is empty")
                .font(.title2)
                .fontWeight(.semibold)
            
            Text("Add some products to get started")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .padding()
    }
}

struct CartContentView: View {
    @EnvironmentObject var cartManager: CartManager
    @Binding var showingCheckout: Bool
    @Binding var showingClearConfirmation: Bool
    
    var body: some View {
        VStack(spacing: 0) {
            // Cart Items List
            List {
                if let cart = cartManager.cart {
                    ForEach(cart.items) { item in
                        CartItemRow(item: item)
                    }
                    .onDelete(perform: deleteItems)
                }
            }
            .listStyle(PlainListStyle())
            
            // Cart Summary and Checkout
            VStack(spacing: 16) {
                Divider()
                
                // Cart Summary
                VStack(spacing: 8) {
                    HStack {
                        Text("Items (\(cartManager.itemCount))")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        Spacer()
                        Text(cartManager.totalAmount)
                            .font(.subheadline)
                    }
                    
                    HStack {
                        Text("Total")
                            .font(.headline)
                            .fontWeight(.semibold)
                        Spacer()
                        Text(cartManager.totalAmount)
                            .font(.headline)
                            .fontWeight(.semibold)
                    }
                }
                .padding(.horizontal)
                
                // Checkout Button
                Button(action: { showingCheckout = true }) {
                    HStack {
                        Image(systemName: "creditcard")
                        Text("Proceed to Checkout")
                            .fontWeight(.semibold)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(12)
                }
                .padding(.horizontal)
                .disabled(cartManager.isLoading)
            }
            .padding(.bottom)
            .background(Color(.systemGray6))
        }
    }
    
    private func deleteItems(offsets: IndexSet) {
        guard let cart = cartManager.cart else { return }
        
        for index in offsets {
            let item = cart.items[index]
            cartManager.removeFromCart(itemId: item.id)
        }
    }
}

struct CartItemRow: View {
    let item: CartItem
    @EnvironmentObject var cartManager: CartManager
    @State private var localQuantity: Int
    
    init(item: CartItem) {
        self.item = item
        self._localQuantity = State(initialValue: item.quantity)
    }
    
    var body: some View {
        HStack(spacing: 12) {
            // Product Image Placeholder
            RoundedRectangle(cornerRadius: 8)
                .fill(Color(.systemGray5))
                .frame(width: 60, height: 60)
                .overlay(
                    Image(systemName: "photo")
                        .font(.title3)
                        .foregroundColor(.gray)
                )
            
            // Product Details
            VStack(alignment: .leading, spacing: 4) {
                Text(item.product.name)
                    .font(.headline)
                    .lineLimit(2)
                
                if let category = item.product.category {
                    Text(category.name)
                        .font(.caption)
                        .foregroundColor(.blue)
                }
                
                Text(item.product.formattedPrice)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            // Quantity Controls
            VStack(spacing: 8) {
                HStack(spacing: 8) {
                    Button(action: decreaseQuantity) {
                        Image(systemName: "minus.circle.fill")
                            .font(.title3)
                            .foregroundColor(localQuantity > 1 ? .blue : .gray)
                    }
                    .disabled(localQuantity <= 1 || cartManager.isLoading)
                    
                    Text("\(localQuantity)")
                        .font(.headline)
                        .frame(minWidth: 25)
                    
                    Button(action: increaseQuantity) {
                        Image(systemName: "plus.circle.fill")
                            .font(.title3)
                            .foregroundColor(localQuantity < item.product.stockQuantity ? .blue : .gray)
                    }
                    .disabled(localQuantity >= item.product.stockQuantity || cartManager.isLoading)
                }
                
                Text(item.totalPrice)
                    .font(.subheadline)
                    .fontWeight(.semibold)
            }
        }
        .padding(.vertical, 8)
        .opacity(cartManager.isLoading ? 0.6 : 1.0)
        .onChange(of: item.quantity) { newValue in
            localQuantity = newValue
        }
    }
    
    private func increaseQuantity() {
        if localQuantity < item.product.stockQuantity {
            localQuantity += 1
            updateQuantity()
        }
    }
    
    private func decreaseQuantity() {
        if localQuantity > 1 {
            localQuantity -= 1
            updateQuantity()
        }
    }
    
    private func updateQuantity() {
        cartManager.updateQuantity(for: item.id, quantity: localQuantity)
    }
}

struct CheckoutView: View {
    @Environment(\.presentationMode) var presentationMode
    @EnvironmentObject var cartManager: CartManager
    @EnvironmentObject var apiClient: APIClient
    @State private var shippingAddress = ""
    @State private var billingAddress = ""
    @State private var useSameAddress = true
    @State private var isProcessing = false
    @State private var orderComplete = false
    @State private var errorMessage = ""
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                if orderComplete {
                    OrderCompleteView {
                        presentationMode.wrappedValue.dismiss()
                    }
                } else {
                    CheckoutFormView(
                        shippingAddress: $shippingAddress,
                        billingAddress: $billingAddress,
                        useSameAddress: $useSameAddress,
                        isProcessing: $isProcessing,
                        errorMessage: $errorMessage,
                        onPlaceOrder: placeOrder
                    )
                }
            }
            .navigationTitle("Checkout")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        presentationMode.wrappedValue.dismiss()
                    }
                    .disabled(isProcessing)
                }
            }
        }
    }
    
    private func placeOrder() {
        guard !shippingAddress.isEmpty else {
            errorMessage = "Please enter a shipping address"
            return
        }
        
        isProcessing = true
        errorMessage = ""
        
        let finalBillingAddress = useSameAddress ? shippingAddress : billingAddress
        
        apiClient.createOrder(
            shippingAddress: shippingAddress,
            billingAddress: finalBillingAddress.isEmpty ? nil : finalBillingAddress
        )
        .sink(
            receiveCompletion: { completion in
                DispatchQueue.main.async {
                    isProcessing = false
                    if case .failure(let error) = completion {
                        errorMessage = error.localizedDescription
                    }
                }
            },
            receiveValue: { order in
                DispatchQueue.main.async {
                    orderComplete = true
                    cartManager.clearCart()
                }
            }
        )
        .store(in: &cartManager.cancellables)
    }
}

struct CheckoutFormView: View {
    @Binding var shippingAddress: String
    @Binding var billingAddress: String
    @Binding var useSameAddress: Bool
    @Binding var isProcessing: Bool
    @Binding var errorMessage: String
    let onPlaceOrder: () -> Void
    @EnvironmentObject var cartManager: CartManager
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Order Summary
                VStack(alignment: .leading, spacing: 12) {
                    Text("Order Summary")
                        .font(.headline)
                    
                    HStack {
                        Text("Items (\(cartManager.itemCount))")
                        Spacer()
                        Text(cartManager.totalAmount)
                    }
                    
                    HStack {
                        Text("Total")
                            .fontWeight(.semibold)
                        Spacer()
                        Text(cartManager.totalAmount)
                            .fontWeight(.semibold)
                    }
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(12)
                
                // Shipping Address
                VStack(alignment: .leading, spacing: 8) {
                    Text("Shipping Address")
                        .font(.headline)
                    
                    TextEditor(text: $shippingAddress)
                        .frame(minHeight: 80)
                        .padding(8)
                        .background(Color(.systemGray6))
                        .cornerRadius(8)
                }
                
                // Billing Address
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Billing Address")
                            .font(.headline)
                        Spacer()
                        Toggle("Same as shipping", isOn: $useSameAddress)
                    }
                    
                    if !useSameAddress {
                        TextEditor(text: $billingAddress)
                            .frame(minHeight: 80)
                            .padding(8)
                            .background(Color(.systemGray6))
                            .cornerRadius(8)
                    }
                }
                
                if !errorMessage.isEmpty {
                    Text(errorMessage)
                        .foregroundColor(.red)
                        .font(.caption)
                }
                
                Button(action: onPlaceOrder) {
                    HStack {
                        if isProcessing {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                .scaleEffect(0.8)
                        }
                        
                        Text(isProcessing ? "Processing..." : "Place Order")
                            .fontWeight(.semibold)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(12)
                }
                .disabled(isProcessing || shippingAddress.isEmpty)
            }
            .padding()
        }
    }
}

struct OrderCompleteView: View {
    let onDismiss: () -> Void
    
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 80))
                .foregroundColor(.green)
            
            Text("Order Placed!")
                .font(.title)
                .fontWeight(.bold)
            
            Text("Thank you for your purchase. You'll receive a confirmation email shortly.")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
            
            Button("Continue Shopping") {
                onDismiss()
            }
            .buttonStyle(.borderedProminent)
        }
        .padding()
    }
}

#Preview {
    CartView()
        .environmentObject(CartManager())
        .environmentObject(APIClient.shared)
}
