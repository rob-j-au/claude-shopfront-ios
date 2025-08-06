import SwiftUI

struct ContentView: View {
    @StateObject private var apiClient = APIClient.shared
    @EnvironmentObject var cartManager: CartManager
    
    var body: some View {
        Group {
            if apiClient.isAuthenticated {
                MainTabView()
            } else {
                LoginView()
            }
        }
        .environmentObject(apiClient)
    }
}

struct MainTabView: View {
    @EnvironmentObject var cartManager: CartManager
    
    var body: some View {
        TabView {
            ProductListView()
                .tabItem {
                    Image(systemName: "list.bullet")
                    Text("Products")
                }
            
            CartView()
                .tabItem {
                    Image(systemName: "cart")
                    Text("Cart")
                }
                .badge(cartManager.itemCount > 0 ? cartManager.itemCount : nil)
            
            ProfileView()
                .tabItem {
                    Image(systemName: "person")
                    Text("Profile")
                }
        }
    }
}

struct ProfileView: View {
    @EnvironmentObject var apiClient: APIClient
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                if let user = apiClient.currentUser {
                    VStack(spacing: 10) {
                        Image(systemName: "person.circle.fill")
                            .font(.system(size: 80))
                            .foregroundColor(.blue)
                        
                        Text(user.fullName.isEmpty ? "User" : user.fullName)
                            .font(.title2)
                            .fontWeight(.semibold)
                        
                        Text(user.email)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .padding()
                }
                
                Spacer()
                
                Button("Sign Out") {
                    apiClient.logout()
                }
                .foregroundColor(.red)
                .padding()
            }
            .navigationTitle("Profile")
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(CartManager())
}
