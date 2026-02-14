import 'package:flutter/foundation.dart';
import '../models/maintenance_request.dart';
import '../services/maintenance_service.dart';

class MaintenanceProvider with ChangeNotifier {
  final MaintenanceService _maintenanceService = MaintenanceService();
  
  List<MaintenanceRequest> _requests = [];
  MaintenanceRequest? _selectedRequest;
  bool _isLoading = false;
  String? _errorMessage;

  List<MaintenanceRequest> get requests => _requests;
  MaintenanceRequest? get selectedRequest => _selectedRequest;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchMaintenanceRequests() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _requests = await _maintenanceService.getMaintenanceRequests();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchMaintenanceRequestById(String id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _selectedRequest = await _maintenanceService.getMaintenanceRequestById(id);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchMaintenanceRequestsByProperty(String propertyId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _requests = await _maintenanceService.getMaintenanceRequestsByProperty(propertyId);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addMaintenanceRequest(MaintenanceRequest request) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final newRequest = await _maintenanceService.createMaintenanceRequest(request);
      _requests.add(newRequest);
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

  Future<bool> updateMaintenanceRequest(MaintenanceRequest request) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final updatedRequest = await _maintenanceService.updateMaintenanceRequest(request);
      final index = _requests.indexWhere((r) => r.id == updatedRequest.id);
      if (index != -1) {
        _requests[index] = updatedRequest;
      }
      _selectedRequest = updatedRequest;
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

  Future<bool> deleteMaintenanceRequest(String id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _maintenanceService.deleteMaintenanceRequest(id);
      _requests.removeWhere((r) => r.id == id);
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

  List<MaintenanceRequest> getPendingRequests() {
    return _requests.where((r) => r.isPending).toList();
  }

  List<MaintenanceRequest> getInProgressRequests() {
    return _requests.where((r) => r.isInProgress).toList();
  }

  List<MaintenanceRequest> getCompletedRequests() {
    return _requests.where((r) => r.isCompleted).toList();
  }

  List<MaintenanceRequest> getUrgentRequests() {
    return _requests.where((r) => r.priority == 'Urgent' && !r.isCompleted).toList();
  }
}
