import Foundation

// MARK: - Product Models
struct Product: Codable, Identifiable {
    let id: Int
    let name: String
    let description: String
    let price: String
    let stockQuantity: Int
    let sku: String
    let active: Bool
    let category: Category?
    
    enum CodingKeys: String, CodingKey {
        case id, name, description, price, sku, active, category
        case stockQuantity = "stock_quantity"
    }
    
    var formattedPrice: String {
        return price
    }
    
    var isInStock: Bool {
        return stockQuantity > 0
    }
}

struct ProductsResponse: Codable {
    let products: [Product]
    let pagination: PaginationInfo?
}

// MARK: - Category Models
struct Category: Codable, Identifiable {
    let id: Int
    let name: String
    let description: String?
    let active: Bool
}

struct CategoriesResponse: Codable {
    let categories: [Category]
}

// MARK: - User Models
struct User: Codable, Identifiable {
    let id: Int
    let email: String
    let firstName: String?
    let lastName: String?
    
    enum CodingKeys: String, CodingKey {
        case id, email
        case firstName = "first_name"
        case lastName = "last_name"
    }
    
    var fullName: String {
        let first = firstName ?? ""
        let last = lastName ?? ""
        return "\(first) \(last)".trimmingCharacters(in: .whitespaces)
    }
}

struct LoginRequest: Codable {
    let email: String
    let password: String
}

struct LoginResponse: Codable {
    let token: String
    let user: User
}

// MARK: - Cart Models
struct CartItem: Codable, Identifiable {
    let id: Int
    let product: Product
    let quantity: Int
    let totalPrice: String
    
    enum CodingKeys: String, CodingKey {
        case id, product, quantity
        case totalPrice = "total_price"
    }
}

struct Cart: Codable {
    let items: [CartItem]
    let totalAmount: String
    let itemCount: Int
    
    enum CodingKeys: String, CodingKey {
        case items
        case totalAmount = "total_amount"
        case itemCount = "item_count"
    }
}

struct AddToCartRequest: Codable {
    let productId: Int
    let quantity: Int
    
    enum CodingKeys: String, CodingKey {
        case productId = "product_id"
        case quantity
    }
}

struct UpdateCartRequest: Codable {
    let quantity: Int
}

// MARK: - Order Models
struct Order: Codable, Identifiable {
    let id: Int
    let status: String
    let totalAmount: String
    let createdAt: String
    let items: [OrderItem]
    
    enum CodingKeys: String, CodingKey {
        case id, status, items
        case totalAmount = "total_amount"
        case createdAt = "created_at"
    }
}

struct OrderItem: Codable, Identifiable {
    let id: Int
    let product: Product
    let quantity: Int
    let price: String
}

struct CreateOrderRequest: Codable {
    let shippingAddress: String
    let billingAddress: String?
    
    enum CodingKeys: String, CodingKey {
        case shippingAddress = "shipping_address"
        case billingAddress = "billing_address"
    }
}

// MARK: - Utility Models
struct PaginationInfo: Codable {
    let currentPage: Int
    let totalPages: Int
    let totalCount: Int
    let perPage: Int
    
    enum CodingKeys: String, CodingKey {
        case currentPage = "current_page"
        case totalPages = "total_pages"
        case totalCount = "total_count"
        case perPage = "per_page"
    }
}

struct APIError: Codable, Error {
    let message: String
    let errors: [String]?
}

// MARK: - Generic API Response
struct APIResponse<T: Codable>: Codable {
    let data: T?
    let message: String?
    let errors: [String]?
}
