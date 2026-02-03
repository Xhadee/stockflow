// Ajoute ces méthodes dans ta classe ApiConfig
class ApiConfig {
  static const String baseUrl = 'http://10.0.2.2/stockflow';

  // URLs existantes...
  static String createProductUrl() => '$baseUrl/product_create.php';
  static String listProductsUrl() => '$baseUrl/product_list.php';
  static String updateProductUrl() => '$baseUrl/product_update.php';
  static String deleteProductUrl() => '$baseUrl/product_delete.php';
  static String createStockMovementUrl() => '$baseUrl/stock_movement_create.php';

  // Nouvelles URLs pour les clients
  static String createCustomerUrl() => '$baseUrl/customer_create.php';
  static String listCustomersUrl() => '$baseUrl/customer_list.php';
  static String getCustomerUrl(String id) => '$baseUrl/customer_get.php?id=$id';
  static String updateCustomerUrl(String id) => '$baseUrl/customer_update.php?id=$id';
  static String deleteCustomerUrl(String id) => '$baseUrl/customer_delete.php?id=$id';
  static String searchCustomersUrl(String query) => '$baseUrl/customer_search.php?q=$query';
}