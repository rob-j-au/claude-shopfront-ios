# Shopfront iOS App

A modern iOS e-commerce application built with SwiftUI that connects to the Rails API backend.

## Features

### 🛍️ Core Shopping Experience
- **Product Catalog**: Browse products with category filtering and search
- **Product Details**: View detailed product information with stock status
- **Shopping Cart**: Add, update, and remove items from cart
- **Checkout**: Complete orders with shipping and billing information
- **User Authentication**: Secure login/logout functionality

### 📱 iOS-Specific Features
- **Native SwiftUI Interface**: Modern, responsive design following iOS design guidelines
- **Tab Navigation**: Easy access to Products, Cart, and Profile
- **Pull-to-Refresh**: Refresh product listings with native gesture
- **Infinite Scroll**: Automatic pagination for large product catalogs
- **Real-time Cart Updates**: Live cart badge updates and quantity management
- **Error Handling**: Graceful error states with retry options

## Architecture

### 🏗️ App Structure
```
ShopfrontApp/
├── Models/
│   └── Models.swift           # Data models matching Rails API
├── Services/
│   ├── APIClient.swift        # HTTP client for Rails API
│   └── CartManager.swift      # Cart state management
├── Views/
│   ├── LoginView.swift        # Authentication screen
│   ├── ProductListView.swift  # Product catalog with filtering
│   ├── ProductDetailView.swift # Individual product details
│   └── CartView.swift         # Shopping cart and checkout
└── ContentView.swift          # Main app navigation
```

### 🔌 API Integration
The app connects to your Rails API at `http://localhost:3000/api/v1/` with the following endpoints:

- **Authentication**: `/tokens` (POST/DELETE), `/tokens/verify` (GET)
- **Products**: `/products` (GET), `/products/:id` (GET)
- **Categories**: `/categories` (GET)
- **Cart**: `/cart` (GET), `/cart/add` (POST), `/cart/update/:id` (PATCH), `/cart/remove/:id` (DELETE), `/cart/clear` (DELETE)
- **Orders**: `/orders` (GET/POST), `/orders/:id` (GET)

## Requirements

- **iOS 17.0+**
- **Xcode 15.0+**
- **Swift 5.9+**
- **Rails API Backend** (running on localhost:3000)

## Setup Instructions

### 1. Prerequisites
Ensure your Rails API is running:
```bash
cd /path/to/shopfront_app
rails server
```

### 2. Open in Xcode
```bash
cd ios_app
open ShopfrontApp.xcodeproj
```

### 3. Configure API Endpoint
If your Rails API runs on a different host/port, update the `baseURL` in `APIClient.swift`:
```swift
private let baseURL = "http://your-api-host:port/api/v1"
```

### 4. Run the App
- Select a simulator or connected device
- Press `Cmd + R` to build and run

## Usage

### 🔐 Authentication
Use the demo credentials provided in the login screen:
- **Email**: `demo@example.com`
- **Password**: `password`

Or create a new user through your Rails API.

### 🛒 Shopping Flow
1. **Browse Products**: View all products or filter by category
2. **Search**: Use the search bar to find specific products
3. **View Details**: Tap any product to see full details
4. **Add to Cart**: Select quantity and add items to cart
5. **Manage Cart**: Update quantities or remove items
6. **Checkout**: Enter shipping/billing information to place order

### 📱 Navigation
- **Products Tab**: Main product catalog
- **Cart Tab**: Shopping cart (shows item count badge)
- **Profile Tab**: User information and logout

## Key Features Explained

### State Management
- **CartManager**: ObservableObject managing cart state across the app
- **APIClient**: Singleton handling all API communications and authentication
- **Environment Objects**: Shared state between views using SwiftUI's dependency injection

### Error Handling
- Network errors are displayed with retry options
- Loading states provide user feedback
- Form validation prevents invalid submissions

### Performance Optimizations
- Lazy loading with pagination for large product lists
- Image placeholders for fast UI rendering
- Efficient list updates using SwiftUI's diffing

## Customization

### 🎨 Styling
The app uses system colors and follows iOS design guidelines. To customize:
- Update colors in `Assets.xcassets/AccentColor.colorset`
- Modify spacing and typography in individual views
- Add custom fonts through the asset catalog

### 🔧 API Configuration
To connect to a different backend:
1. Update `baseURL` in `APIClient.swift`
2. Modify model structures in `Models.swift` if API responses differ
3. Update authentication flow if using different token format

## Troubleshooting

### Common Issues

**App won't connect to API**
- Ensure Rails server is running on localhost:3000
- Check iOS Simulator allows localhost connections
- Verify API endpoints return expected JSON format

**Authentication fails**
- Confirm user exists in Rails database
- Check token format matches expected Bearer token
- Verify `/tokens/verify` endpoint works

**Cart not updating**
- Ensure user is authenticated
- Check cart API endpoints return proper JSON
- Verify CartManager is properly injected as environment object

### Debug Mode
Enable additional logging by adding print statements in:
- `APIClient.swift` for network requests
- `CartManager.swift` for cart operations
- Individual views for UI state changes

## Contributing

When adding new features:
1. Follow SwiftUI best practices
2. Maintain consistent error handling
3. Update models if API changes
4. Add loading states for async operations
5. Test on both iPhone and iPad

## License

This iOS app is part of the Shopfront e-commerce project.
