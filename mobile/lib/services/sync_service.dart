import 'dart:convert';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../database/database_helper.dart';
import '../services/property_service.dart';
import '../services/tenant_service.dart';
import '../models/property.dart';
import '../models/tenant.dart';

class SyncService {
  static final SyncService _instance = SyncService._internal();
  factory SyncService() => _instance;
  SyncService._internal();

  final DatabaseHelper _db = DatabaseHelper();
  final PropertyService _propertyService = PropertyService();
  final TenantService _tenantService = TenantService();
  final Connectivity _connectivity = Connectivity();

  bool _isSyncing = false;

  /// Check if device is online
  Future<bool> isOnline() async {
    final connectivityResult = await _connectivity.checkConnectivity();
    return connectivityResult != ConnectivityResult.none;
  }

  /// Sync all data from server to local database
  Future<void> syncFromServer() async {
    if (_isSyncing) return;
    _isSyncing = true;

    try {
      final online = await isOnline();
      if (!online) {
        print('Device is offline, skipping sync');
        return;
      }

      // Sync properties
      await _syncPropertiesFromServer();

      // Sync tenants
      await _syncTenantsFromServer();

      // Sync payments and maintenance requests similarly...

      print('Sync from server completed');
    } catch (e) {
      print('Error syncing from server: $e');
    } finally {
      _isSyncing = false;
    }
  }

  Future<void> _syncPropertiesFromServer() async {
    try {
      final properties = await _propertyService.getProperties();
      
      for (var property in properties) {
        final existing = await _db.getProperty(property.id);
        if (existing == null) {
          await _db.insertProperty(property);
        } else {
          await _db.updateProperty(property);
        }
      }
    } catch (e) {
      print('Error syncing properties: $e');
    }
  }

  Future<void> _syncTenantsFromServer() async {
    try {
      final tenants = await _tenantService.getTenants();
      
      for (var tenant in tenants) {
        // Check if exists, then insert or update
        await _db.insertTenant(tenant);
      }
    } catch (e) {
      print('Error syncing tenants: $e');
    }
  }

  /// Sync pending changes from local database to server
  Future<void> syncToServer() async {
    if (_isSyncing) return;
    _isSyncing = true;

    try {
      final online = await isOnline();
      if (!online) {
        print('Device is offline, changes will be synced later');
        return;
      }

      final queue = await _db.getSyncQueue();
      
      for (var item in queue) {
        try {
          await _processSyncQueueItem(item);
          await _db.removeSyncQueueItem(item['id']);
        } catch (e) {
          print('Error syncing item ${item['id']}: $e');
          // Keep in queue for retry
        }
      }

      print('Sync to server completed');
    } catch (e) {
      print('Error syncing to server: $e');
    } finally {
      _isSyncing = false;
    }
  }

  Future<void> _processSyncQueueItem(Map<String, dynamic> item) async {
    final entityType = item['entityType'];
    final operation = item['operation'];
    final data = jsonDecode(item['data']);

    switch (entityType) {
      case 'property':
        await _syncProperty(operation, data);
        break;
      case 'tenant':
        await _syncTenant(operation, data);
        break;
      // Add other entity types...
    }
  }

  Future<void> _syncProperty(String operation, Map<String, dynamic> data) async {
    final property = Property.fromJson(data);
    
    switch (operation) {
      case 'create':
        await _propertyService.createProperty(property);
        break;
      case 'update':
        await _propertyService.updateProperty(property);
        break;
      case 'delete':
        await _propertyService.deleteProperty(property.id);
        break;
    }
  }

  Future<void> _syncTenant(String operation, Map<String, dynamic> data) async {
    final tenant = Tenant.fromJson(data);
    
    switch (operation) {
      case 'create':
        await _tenantService.createTenant(tenant);
        break;
      case 'update':
        await _tenantService.updateTenant(tenant);
        break;
      case 'delete':
        await _tenantService.deleteTenant(tenant.id);
        break;
    }
  }

  /// Add item to sync queue for later synchronization
  Future<void> queueForSync(String entityType, String entityId, String operation, dynamic data) async {
    await _db.addToSyncQueue(
      entityType,
      entityId,
      operation,
      jsonEncode(data),
    );
  }

  /// Full sync - both directions
  Future<void> fullSync() async {
    await syncFromServer();
    await syncToServer();
  }

  /// Set up automatic sync on connectivity change
  void enableAutoSync() {
    _connectivity.onConnectivityChanged.listen((result) {
      if (result != ConnectivityResult.none) {
        print('Connectivity restored, syncing...');
        fullSync();
      }
    });
  }

  /// Get sync queue count
  Future<int> getPendingSyncCount() async {
    final queue = await _db.getSyncQueue();
    return queue.length;
  }
}
