import '../models/payment.dart';
import 'api_service.dart';

class PaymentService {
  final ApiService _apiService = ApiService();

  Future<List<Payment>> getPayments() async {
    final response = await _apiService.get('/payments');
    final List<dynamic> data = response.data;
    return data.map((json) => Payment.fromJson(json)).toList();
  }

  Future<Payment> getPaymentById(String id) async {
    final response = await _apiService.get('/payments/$id');
    return Payment.fromJson(response.data);
  }

  Future<List<Payment>> getPaymentsByTenant(String tenantId) async {
    final response = await _apiService.get(
      '/payments',
      queryParameters: {'tenantId': tenantId},
    );
    final List<dynamic> data = response.data;
    return data.map((json) => Payment.fromJson(json)).toList();
  }

  Future<List<Payment>> getPaymentsByProperty(String propertyId) async {
    final response = await _apiService.get(
      '/payments',
      queryParameters: {'propertyId': propertyId},
    );
    final List<dynamic> data = response.data;
    return data.map((json) => Payment.fromJson(json)).toList();
  }

  Future<Payment> createPayment(Payment payment) async {
    final response = await _apiService.post(
      '/payments',
      data: payment.toJson(),
    );
    return Payment.fromJson(response.data);
  }

  Future<Payment> updatePayment(Payment payment) async {
    final response = await _apiService.put(
      '/payments/${payment.id}',
      data: payment.toJson(),
    );
    return Payment.fromJson(response.data);
  }

  Future<void> deletePayment(String id) async {
    await _apiService.delete('/payments/$id');
  }
}
