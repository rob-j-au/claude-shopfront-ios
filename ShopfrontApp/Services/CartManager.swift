import Foundation
import Combine

class CartManager: ObservableObject {
    @Published var cart: Cart?
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let apiClient = APIClient.shared
    private var cancellables = Set<AnyCancellable>()
    
    var itemCount: Int {
        return cart?.itemCount ?? 0
    }
    
    var totalAmount: String {
        return cart?.totalAmount ?? "$0.00"
    }
    
    var isEmpty: Bool {
        return cart?.items.isEmpty ?? true
    }
    
    init() {
        // Load cart when manager is initialized
        loadCart()
    }
    
    func loadCart() {
        isLoading = true
        errorMessage = nil
        
        apiClient.fetchCart()
            .sink(
                receiveCompletion: { [weak self] completion in
                    DispatchQueue.main.async {
                        self?.isLoading = false
                        if case .failure(let error) = completion {
                            self?.errorMessage = error.localizedDescription
                        }
                    }
                },
                receiveValue: { [weak self] cart in
                    DispatchQueue.main.async {
                        self?.cart = cart
                    }
                }
            )
            .store(in: &cancellables)
    }
    
    func addToCart(product: Product, quantity: Int = 1) {
        isLoading = true
        errorMessage = nil
        
        apiClient.addToCart(productId: product.id, quantity: quantity)
            .sink(
                receiveCompletion: { [weak self] completion in
                    DispatchQueue.main.async {
                        self?.isLoading = false
                        if case .failure(let error) = completion {
                            self?.errorMessage = error.localizedDescription
                        }
                    }
                },
                receiveValue: { [weak self] cart in
                    DispatchQueue.main.async {
                        self?.cart = cart
                    }
                }
            )
            .store(in: &cancellables)
    }
    
    func updateQuantity(for itemId: Int, quantity: Int) {
        if quantity <= 0 {
            removeFromCart(itemId: itemId)
            return
        }
        
        isLoading = true
        errorMessage = nil
        
        apiClient.updateCartItem(itemId: itemId, quantity: quantity)
            .sink(
                receiveCompletion: { [weak self] completion in
                    DispatchQueue.main.async {
                        self?.isLoading = false
                        if case .failure(let error) = completion {
                            self?.errorMessage = error.localizedDescription
                        }
                    }
                },
                receiveValue: { [weak self] cart in
                    DispatchQueue.main.async {
                        self?.cart = cart
                    }
                }
            )
            .store(in: &cancellables)
    }
    
    func removeFromCart(itemId: Int) {
        isLoading = true
        errorMessage = nil
        
        apiClient.removeFromCart(itemId: itemId)
            .sink(
                receiveCompletion: { [weak self] completion in
                    DispatchQueue.main.async {
                        self?.isLoading = false
                        if case .failure(let error) = completion {
                            self?.errorMessage = error.localizedDescription
                        }
                    }
                },
                receiveValue: { [weak self] cart in
                    DispatchQueue.main.async {
                        self?.cart = cart
                    }
                }
            )
            .store(in: &cancellables)
    }
    
    func clearCart() {
        isLoading = true
        errorMessage = nil
        
        apiClient.clearCart()
            .sink(
                receiveCompletion: { [weak self] completion in
                    DispatchQueue.main.async {
                        self?.isLoading = false
                        if case .failure(let error) = completion {
                            self?.errorMessage = error.localizedDescription
                        }
                    }
                },
                receiveValue: { [weak self] _ in
                    DispatchQueue.main.async {
                        self?.cart = Cart(items: [], totalAmount: "$0.00", itemCount: 0)
                    }
                }
            )
            .store(in: &cancellables)
    }
    
    func getQuantity(for productId: Int) -> Int {
        return cart?.items.first { $0.product.id == productId }?.quantity ?? 0
    }
    
    func isProductInCart(_ productId: Int) -> Bool {
        return cart?.items.contains { $0.product.id == productId } ?? false
    }
}
