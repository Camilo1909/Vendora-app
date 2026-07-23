import '../config/api_client.dart';

class ApiService {
  final ApiClient _api = ApiClient();

  // Products
  Future<List<dynamic>> getProducts({String? search, String? type}) async {
    final params = <String, dynamic>{};
    if (search != null) params['search'] = search;
    if (type != null) params['type'] = type;
    final response = await _api.get('/products/', params: params);
    return response.data;
  }

  Future<Map<String, dynamic>> createProduct(Map<String, dynamic> data) async {
    final response = await _api.post('/products/', data: data);
    return response.data;
  }

  Future<Map<String, dynamic>> updateProduct(
      int id, Map<String, dynamic> data) async {
    final response = await _api.put('/products/$id/', data: data);
    return response.data;
  }

  Future<void> deleteProduct(int id) async {
    await _api.delete('/products/$id/');
  }

  // Clients
  Future<List<dynamic>> getClients({String? search}) async {
    final params = <String, dynamic>{};
    if (search != null) params['search'] = search;
    final response = await _api.get('/clients/', params: params);
    return response.data;
  }

  Future<Map<String, dynamic>> createClient(Map<String, dynamic> data) async {
    final response = await _api.post('/clients/', data: data);
    return response.data;
  }

  Future<Map<String, dynamic>> updateClient(
      int id, Map<String, dynamic> data) async {
    final response = await _api.put('/clients/$id/', data: data);
    return response.data;
  }

  Future<Map<String, dynamic>> getClient(int id) async {
    final response = await _api.get('/clients/$id/');
    return response.data;
  }

  Future<List<dynamic>> getClientSales(int clientId) async {
    final response = await _api.get('/clients/$clientId/sales/');
    return response.data;
  }

  // Sales
  Future<List<dynamic>> getSales({String? type, String? date}) async {
    final params = <String, dynamic>{};
    if (type != null) params['type'] = type;
    if (date != null) params['date'] = date;
    final response = await _api.get('/sales/', params: params);
    return response.data;
  }

  Future<Map<String, dynamic>> createSale(Map<String, dynamic> data) async {
    final response = await _api.post('/sales/', data: data);
    return response.data;
  }

  Future<Map<String, dynamic>> getSale(int id) async {
    final response = await _api.get('/sales/$id/');
    return response.data;
  }

  Future<List<dynamic>> getInstallments(int saleId) async {
    final response = await _api.get('/sales/$saleId/installments/');
    return response.data;
  }

  // Payments
  Future<Map<String, dynamic>> createPayment(
      int saleId, Map<String, dynamic> data) async {
    final response = await _api.post('/sales/$saleId/payments/', data: data);
    return response.data;
  }

  Future<List<dynamic>> getPayments(int saleId) async {
    final response = await _api.get('/sales/$saleId/payments/');
    return response.data;
  }

  // Dashboard
  Future<Map<String, dynamic>> getDashboardSummary() async {
    final response = await _api.get('/dashboard/summary/');
    return response.data;
  }

  Future<Map<String, dynamic>> getWalletSummary() async {
    final response = await _api.get('/dashboard/wallet/');
    return response.data;
  }

  Future<Map<String, dynamic>> getTodayPayments() async {
    final response = await _api.get('/dashboard/today-payments/');
    return response.data;
  }

  Future<Map<String, dynamic>> getOverdue() async {
    final response = await _api.get('/dashboard/overdue/');
    return response.data;
  }
}
