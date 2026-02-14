import '../models/property.dart';
import 'api_service.dart';

class PropertyService {
  final ApiService _apiService = ApiService();

  Future<List<Property>> getProperties() async {
    final response = await _apiService.get('/properties');
    final List<dynamic> data = response.data;
    return data.map((json) => Property.fromJson(json)).toList();
  }

  Future<Property> getPropertyById(String id) async {
    final response = await _apiService.get('/properties/$id');
    return Property.fromJson(response.data);
  }

  Future<Property> createProperty(Property property) async {
    final response = await _apiService.post(
      '/properties',
      data: property.toJson(),
    );
    return Property.fromJson(response.data);
  }

  Future<Property> updateProperty(Property property) async {
    final response = await _apiService.put(
      '/properties/${property.id}',
      data: property.toJson(),
    );
    return Property.fromJson(response.data);
  }

  Future<void> deleteProperty(String id) async {
    await _apiService.delete('/properties/$id');
  }
}
