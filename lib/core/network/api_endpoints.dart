class ApiEndpoints {
  ApiEndpoints._();

  static const String domain = 'https://ecombackend.ushu.pk';

  static const String baseUrl = '$domain/api';

  // Google OAuth (Native Google Sign-In - Buyer only)
  static const String googleLoginBuyer = '$baseUrl/buyer/google-login';
  static const String googleServerClientId =
      '1089242191763-g8544tmmljjgbqn04u7fqldvaiflurkk.apps.googleusercontent.com';

   // Buyer Authentification
  static const String registerBuyer = '$baseUrl/buyer/register';
  static const String loginBuyer = '$baseUrl/buyer/login';
  static const String verifyEmail = '$baseUrl/buyer/verify-email';
  static const String resendOtp = '$baseUrl/buyer/resend-otp';
  static const String forgetPassword = '$baseUrl/buyer/forget-password';
  static const String resetPassword = '$baseUrl/buyer/reset';
  static const String deleteBuyerAccount = '$baseUrl/buyer/delete-account';
  static const String buyerProfile = '$baseUrl/buyer/profile';
  static const String updateBuyerProfile = '$baseUrl/buyer/update-profile';

  // Home apis
  static const String allHomepageProducts = '$baseUrl/product/all-homepage';
  static const String singleProduct = '$baseUrl/product/single/';
  static const String flashSale = '$baseUrl/flashSale/active';
  static const String trendingProducts = '$baseUrl/product/trending';
  static const String homeBanner = '$baseUrl/banner/homepage';

  // Catagories apis
  static const String categoriesWithImages = '$baseUrl/category/categories-withImages';
   //Chat and add to cart
  static const String chatMessage = '$baseUrl/chat/message';
  static const String addToCart = '$baseUrl/cart/add';
  static const String getCart = '$baseUrl/cart/all';
  static String removeCartItem(String itemId) => '$baseUrl/cart/items/$itemId';
  static String updateCartQuantity(String itemId) => '$baseUrl/cart/quantity/$itemId';
  static const String selectCartItem = '$baseUrl/cart/select';
  static String getStore(String id) => '$domain/store/get/$id';
  static const String checkout = '$baseUrl/order/place';
  static const String addAddress = '$baseUrl/address/add';
  static const String getAddresses = '$baseUrl/address/all';

  // Order
  static const String myOrders = '$baseUrl/order/my-orders';
  static String cancelOrder(String orderId) => '$baseUrl/order/cancel/$orderId';

  // Wishlist
  static const String addWishlist = '$baseUrl/wishlist/add';
  static const String getWishlist = '$baseUrl/wishlist/item';
  static String removeWishlist(String productId) => '$baseUrl/wishlist/remove/$productId';

  // Contact
  static const String contactUs = '$baseUrl/contact/sendMessage';

  // Reviews
  static String createReview(String productId) => '$baseUrl/review/create/$productId';
  static String getReviews(String productId) => '$baseUrl/review/all/$productId';
  static String voteReview(String reviewId) => '$baseUrl/review/vote/$reviewId';

  // Returns
  static const String createReturnRequest = '$baseUrl/return/create-request';
  static const String getBuyerReturnRequests = '$baseUrl/return/buyer-request';

  // Reporting API (Buyer & Seller)
  static const String createReport = '$baseUrl/report/';
  
  // Search
  static String searchKeyword(String keyword) => '$baseUrl/search/keyword?keyword=${Uri.encodeComponent(keyword)}';


  // ============================================
        //     SELLER APIS
  // ============================================

  // Authentification
  static const String createSeller = '$baseUrl/seller/create';
  static const String verifySellerEmail = '$baseUrl/seller/verify-email';
  static const String resendSellerOtp = '$baseUrl/seller/resend-otp';
  static const String loginSeller = '$baseUrl/seller/login';
  static const String sellerMe = '$baseUrl/seller/me';
  static const String updateSellerProfile = '$baseUrl/seller/update-profile';
  static const String sellerForgetPassword = '$baseUrl/seller/forget-password';
  static const String deleteSellerAccount = '$baseUrl/seller/delete-account';

   // Create Store
  static const String createStore = '$domain/store/create';
  static const String myStore = '$domain/store/my-store';
  static const String updateStore = '$domain/store/update';

  // Manage Products
  static String createProduct(String storeId) => '$baseUrl/product/create/$storeId';
  static String bulkUploadProducts(String storeId) => '$baseUrl/bulk/stores/$storeId/products';
  static String getAllProductsByStore(String storeId) => '$baseUrl/product/all/$storeId';
  static String deleteProduct(String productId) => '$baseUrl/product/delete/$productId';
  static String updateProduct(String productId) => '$baseUrl/product/update-product/$productId';
     // Seller Dashboard
  static const String sellerDashboardStats = '$baseUrl/dashboard/stats';
  static const String sellerDeliveredStats = '$baseUrl/seller/delivered-stats';

  // Flash Sale
  static const String createFlashSale = '$baseUrl/flashSale/create';
  static const String getAllFlashSales = '$baseUrl/flashSale/all';
  static String updateFlashSale(String id) => '$baseUrl/flashSale/update/$id';
  static String deleteFlashSale(String id) => '$baseUrl/flashSale/delete/$id';

   // All Order product
  static const String sellerOrders = '$baseUrl/order/seller-orders';
  static const String sellerDeliveredOrders = '$baseUrl/order/delivered-orders';
  static const String sellerRefundedOrders = '$baseUrl/return/seller-refunded-orders';

  // Seller Promotions & Banners
  static const String sellerPromotions = '$baseUrl/seller/promotion';
  static const String createBanner = '$baseUrl/banner/create';
  static const String getAllBanners = '$baseUrl/banner/all';
  static String updateSellerBanner(String id) => '$baseUrl/banner/update-seller/$id';

  // Seller Copilot AI
  static const String copilotGenerateFromImage = '$baseUrl/seller-copilot/generate-from-image';

  // Seller Financial Report
  static const String sellerFinancialReport = 'https://seller.ushu.pk/financial-report';
}
