import '../models/tenant.dart';
import 'api_service.dart';

class TenantService {
  final ApiService _apiService = ApiService();

  Future<List<Tenant>> getTenants() async {
    final response = await _apiService.get('/tenants');
    final List<dynamic> data = response.data;
    return data.map((json) => Tenant.fromJson(json)).toList();
  }

  Future<Tenant> getTenantById(String id) async {
    final response = await _apiService.get('/tenants/$id');
    return Tenant.fromJson(response.data);
  }

  Future<List<Tenant>> getTenantsByProperty(String propertyId) async {
    final response = await _apiService.get(
      '/tenants',
      queryParameters: {'propertyId': propertyId},
    );
    final List<dynamic> data = response.data;
    return data.map((json) => Tenant.fromJson(json)).toList();
  }

  Future<Tenant> createTenant(Tenant tenant) async {
    final response = await _apiService.post(
      '/tenants',
      data: tenant.toJson(),
    );
    return Tenant.fromJson(response.data);
  }

  Future<Tenant> updateTenant(Tenant tenant) async {
    final response = await _apiService.put(
      '/tenants/${tenant.id}',
      data: tenant.toJson(),
    );
    return Tenant.fromJson(response.data);
  }

  Future<void> deleteTenant(String id) async {
    await _apiService.delete('/tenants/$id');
  }
}
