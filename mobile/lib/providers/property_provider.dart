import 'package:flutter/foundation.dart';
import '../models/property.dart';
import '../services/property_service.dart';

class PropertyProvider with ChangeNotifier {
  final PropertyService _propertyService = PropertyService();
  
  List<Property> _properties = [];
  Property? _selectedProperty;
  bool _isLoading = false;
  String? _errorMessage;

  List<Property> get properties => _properties;
  Property? get selectedProperty => _selectedProperty;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchProperties() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _properties = await _propertyService.getProperties();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchPropertyById(String id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _selectedProperty = await _propertyService.getPropertyById(id);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addProperty(Property property) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final newProperty = await _propertyService.createProperty(property);
      _properties.add(newProperty);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateProperty(Property property) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final updatedProperty = await _propertyService.updateProperty(property);
      final index = _properties.indexWhere((p) => p.id == updatedProperty.id);
      if (index != -1) {
        _properties[index] = updatedProperty;
      }
      _selectedProperty = updatedProperty;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteProperty(String id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _propertyService.deleteProperty(id);
      _properties.removeWhere((p) => p.id == id);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  List<Property> getOccupiedProperties() {
    return _properties.where((p) => p.isOccupied).toList();
  }

  List<Property> getVacantProperties() {
    return _properties.where((p) => !p.isOccupied).toList();
  }
}
