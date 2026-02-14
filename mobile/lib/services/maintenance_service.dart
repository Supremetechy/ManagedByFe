import '../models/maintenance_request.dart';
import 'api_service.dart';

class MaintenanceService {
  final ApiService _apiService = ApiService();

  Future<List<MaintenanceRequest>> getMaintenanceRequests() async {
    final response = await _apiService.get('/maintenance');
    final List<dynamic> data = response.data;
    return data.map((json) => MaintenanceRequest.fromJson(json)).toList();
  }

  Future<MaintenanceRequest> getMaintenanceRequestById(String id) async {
    final response = await _apiService.get('/maintenance/$id');
    return MaintenanceRequest.fromJson(response.data);
  }

  Future<List<MaintenanceRequest>> getMaintenanceRequestsByProperty(String propertyId) async {
    final response = await _apiService.get(
      '/maintenance',
      queryParameters: {'propertyId': propertyId},
    );
    final List<dynamic> data = response.data;
    return data.map((json) => MaintenanceRequest.fromJson(json)).toList();
  }

  Future<MaintenanceRequest> createMaintenanceRequest(MaintenanceRequest request) async {
    final response = await _apiService.post(
      '/maintenance',
      data: request.toJson(),
    );
    return MaintenanceRequest.fromJson(response.data);
  }

  Future<MaintenanceRequest> updateMaintenanceRequest(MaintenanceRequest request) async {
    final response = await _apiService.put(
      '/maintenance/${request.id}',
      data: request.toJson(),
    );
    return MaintenanceRequest.fromJson(response.data);
  }

  Future<void> deleteMaintenanceRequest(String id) async {
    await _apiService.delete('/maintenance/$id');
  }
}
