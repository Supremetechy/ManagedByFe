import 'package:flutter/foundation.dart';
import '../models/tenant.dart';
import '../services/tenant_service.dart';

class TenantProvider with ChangeNotifier {
  final TenantService _tenantService = TenantService();
  
  List<Tenant> _tenants = [];
  Tenant? _selectedTenant;
  bool _isLoading = false;
  String? _errorMessage;

  List<Tenant> get tenants => _tenants;
  Tenant? get selectedTenant => _selectedTenant;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchTenants() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _tenants = await _tenantService.getTenants();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchTenantById(String id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _selectedTenant = await _tenantService.getTenantById(id);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchTenantsByProperty(String propertyId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _tenants = await _tenantService.getTenantsByProperty(propertyId);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addTenant(Tenant tenant) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final newTenant = await _tenantService.createTenant(tenant);
      _tenants.add(newTenant);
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

  Future<bool> updateTenant(Tenant tenant) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final updatedTenant = await _tenantService.updateTenant(tenant);
      final index = _tenants.indexWhere((t) => t.id == updatedTenant.id);
      if (index != -1) {
        _tenants[index] = updatedTenant;
      }
      _selectedTenant = updatedTenant;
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

  Future<bool> deleteTenant(String id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _tenantService.deleteTenant(id);
      _tenants.removeWhere((t) => t.id == id);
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

  List<Tenant> getActiveTenants() {
    return _tenants.where((t) => t.isLeaseActive).toList();
  }

  List<Tenant> getExpiringLeases({int days = 30}) {
    return _tenants.where((t) => 
      t.isLeaseActive && 
      t.daysUntilLeaseExpiry > 0 && 
      t.daysUntilLeaseExpiry <= days
    ).toList();
  }
}
