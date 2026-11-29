class AppRoutes {
  // Auth Routes
  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String sellerRegister = '/seller-register';
  static const String forgotPassword = '/forgot-password';
  static const String otpVerification = '/otp-verification';
  
  // Customer Routes
  static const String customerHome = '/customer/home';
  static const String productList = '/customer/products';
  static const String productDetail = '/customer/product-detail';
  static const String cart = '/customer/cart';
  static const String checkout = '/customer/checkout';
  static const String orderConfirmation = '/customer/order-confirmation';
  static const String myOrders = '/customer/orders';
  static const String orderTracking = '/customer/order-tracking';
  static const String wishlist = '/customer/wishlist';
  static const String customerProfile = '/customer/profile';
  
  // Seller Routes
  static const String sellerDashboard = '/seller/dashboard';
  static const String sellerProducts = '/seller/products';
  static const String addProduct = '/seller/add-product';
  static const String editProduct = '/seller/edit-product';
  static const String sellerOrders = '/seller/orders';
  static const String sellerOrderDetail = '/seller/order-detail';
  static const String earnings = '/seller/earnings';
  static const String withdraw = '/seller/withdraw';
  static const String storeProfile = '/seller/store-profile';
  
  // Payment Routes
  static const String paymentMethods = '/payment/methods';
  static const String paymentWebview = '/payment/webview';
  static const String paymentSuccess = '/payment/success';
  static const String paymentFailed = '/payment/failed';
  
  // Shared Routes
  static const String search = '/search';
  static const String profile = '/profile';
  static const String editProfile = '/edit-profile';
  static const String settings = '/settings';
  static const String about = '/about';
  static const String helpSupport = '/help-support';
  static const String termsConditions = '/terms-conditions';
  static const String privacyPolicy = '/privacy-policy';
  static const String addressManagement = '/address-management';
  static const String addressList = '/address-list';
  static const String addAddress = '/add-address';
  static const String editAddress = '/edit-address';
  static const String notifications = '/notifications';
  static const String changePassword = '/change-password';
  static const String checkoutAddress = '/checkout/address';
  static const String checkoutPayment = '/checkout/payment';
}