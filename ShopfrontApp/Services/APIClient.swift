import Foundation
import Combine

class APIClient: ObservableObject {
    static let shared = APIClient()
    
    private let baseURL = "http://localhost:3000/api/v1"
    private let session = URLSession.shared
    private var cancellables = Set<AnyCancellable>()
    
    @Published var isAuthenticated = false
    @Published var currentUser: User?
    
    private var authToken: String? {
        get {
            UserDefaults.standard.string(forKey: "auth_token")
        }
        set {
            UserDefaults.standard.set(newValue, forKey: "auth_token")
            isAuthenticated = newValue != nil
        }
    }
    
    init() {
        // Check if user is already authenticated
        if authToken != nil {
            isAuthenticated = true
            // Optionally verify token validity
            verifyToken()
        }
    }
    
    // MARK: - Generic Request Method
    private func makeRequest<T: Codable>(
        endpoint: String,
        method: HTTPMethod = .GET,
        body: Data? = nil,
        responseType: T.Type
    ) -> AnyPublisher<T, Error> {
        guard let url = URL(string: "\(baseURL)\(endpoint)") else {
            return Fail(error: URLError(.badURL))
                .eraseToAnyPublisher()
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = method.rawValue
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        // Add authentication token if available
        if let token = authToken {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        
        if let body = body {
            request.httpBody = body
        }
        
        return session.dataTaskPublisher(for: request)
            .map(\.data)
            .decode(type: T.self, decoder: JSONDecoder())
            .receive(on: DispatchQueue.main)
            .eraseToAnyPublisher()
    }
    
    // MARK: - Authentication
    func login(email: String, password: String) -> AnyPublisher<LoginResponse, Error> {
        let loginRequest = LoginRequest(email: email, password: password)
        
        guard let body = try? JSONEncoder().encode(loginRequest) else {
            return Fail(error: APIError(message: "Failed to encode login request", errors: nil))
                .eraseToAnyPublisher()
        }
        
        return makeRequest(endpoint: "/tokens", method: .POST, body: body, responseType: LoginResponse.self)
            .handleEvents(receiveOutput: { [weak self] response in
                self?.authToken = response.token
                self?.currentUser = response.user
            })
            .eraseToAnyPublisher()
    }
    
    func logout() {
        if authToken != nil {
            makeRequest(endpoint: "/tokens", method: .DELETE, responseType: APIResponse<String>.self)
                .sink(
                    receiveCompletion: { _ in },
                    receiveValue: { _ in }
                )
                .store(in: &cancellables)
        }
        
        authToken = nil
        currentUser = nil
    }
    
    func verifyToken() {
        guard authToken != nil else {
            isAuthenticated = false
            return
        }
        
        makeRequest(endpoint: "/tokens/verify", method: .GET, responseType: User.self)
            .sink(
                receiveCompletion: { [weak self] completion in
                    if case .failure = completion {
                        self?.authToken = nil
                        self?.currentUser = nil
                    }
                },
                receiveValue: { [weak self] user in
                    self?.currentUser = user
                    self?.isAuthenticated = true
                }
            )
            .store(in: &cancellables)
    }
    
    // MARK: - Products
    func fetchProducts(page: Int = 1, categoryId: Int? = nil) -> AnyPublisher<ProductsResponse, Error> {
        var endpoint = "/products?page=\(page)"
        if let categoryId = categoryId {
            endpoint += "&category_id=\(categoryId)"
        }
        
        return makeRequest(endpoint: endpoint, responseType: ProductsResponse.self)
    }
    
    func fetchProduct(id: Int) -> AnyPublisher<Product, Error> {
        return makeRequest(endpoint: "/products/\(id)", responseType: Product.self)
    }
    
    // MARK: - Categories
    func fetchCategories() -> AnyPublisher<CategoriesResponse, Error> {
        return makeRequest(endpoint: "/categories", responseType: CategoriesResponse.self)
    }
    
    // MARK: - Cart
    func fetchCart() -> AnyPublisher<Cart, Error> {
        return makeRequest(endpoint: "/cart", responseType: Cart.self)
    }
    
    func addToCart(productId: Int, quantity: Int = 1) -> AnyPublisher<Cart, Error> {
        let request = AddToCartRequest(productId: productId, quantity: quantity)
        
        guard let body = try? JSONEncoder().encode(request) else {
            return Fail(error: APIError(message: "Failed to encode cart request", errors: nil))
                .eraseToAnyPublisher()
        }
        
        return makeRequest(endpoint: "/cart/add", method: .POST, body: body, responseType: Cart.self)
    }
    
    func updateCartItem(itemId: Int, quantity: Int) -> AnyPublisher<Cart, Error> {
        let request = UpdateCartRequest(quantity: quantity)
        
        guard let body = try? JSONEncoder().encode(request) else {
            return Fail(error: APIError(message: "Failed to encode update request", errors: nil))
                .eraseToAnyPublisher()
        }
        
        return makeRequest(endpoint: "/cart/update/\(itemId)", method: .PATCH, body: body, responseType: Cart.self)
    }
    
    func removeFromCart(itemId: Int) -> AnyPublisher<Cart, Error> {
        return makeRequest(endpoint: "/cart/remove/\(itemId)", method: .DELETE, responseType: Cart.self)
    }
    
    func clearCart() -> AnyPublisher<APIResponse<String>, Error> {
        return makeRequest(endpoint: "/cart/clear", method: .DELETE, responseType: APIResponse<String>.self)
    }
    
    // MARK: - Orders
    func fetchOrders() -> AnyPublisher<[Order], Error> {
        return makeRequest(endpoint: "/orders", responseType: [Order].self)
    }
    
    func createOrder(shippingAddress: String, billingAddress: String? = nil) -> AnyPublisher<Order, Error> {
        let request = CreateOrderRequest(shippingAddress: shippingAddress, billingAddress: billingAddress)
        
        guard let body = try? JSONEncoder().encode(request) else {
            return Fail(error: APIError(message: "Failed to encode order request", errors: nil))
                .eraseToAnyPublisher()
        }
        
        return makeRequest(endpoint: "/orders", method: .POST, body: body, responseType: Order.self)
    }
    
    func fetchOrder(id: Int) -> AnyPublisher<Order, Error> {
        return makeRequest(endpoint: "/orders/\(id)", responseType: Order.self)
    }
}

// MARK: - HTTP Method Enum
enum HTTPMethod: String {
    case GET = "GET"
    case POST = "POST"
    case PUT = "PUT"
    case PATCH = "PATCH"
    case DELETE = "DELETE"
}
