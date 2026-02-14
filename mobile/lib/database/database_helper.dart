import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/property.dart';
import '../models/tenant.dart';
import '../models/payment.dart';
import '../models/maintenance_request.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final databasePath = await getDatabasesPath();
    final path = join(databasePath, 'managed_by_fe.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // Properties table
    await db.execute('''
      CREATE TABLE properties(
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        address TEXT NOT NULL,
        city TEXT NOT NULL,
        state TEXT NOT NULL,
        zipCode TEXT NOT NULL,
        propertyType TEXT NOT NULL,
        numberOfUnits INTEGER NOT NULL,
        squareFeet REAL,
        bedrooms INTEGER,
        bathrooms INTEGER,
        monthlyRent REAL,
        description TEXT,
        images TEXT,
        ownerId TEXT NOT NULL,
        isOccupied INTEGER NOT NULL,
        createdAt TEXT NOT NULL,
        updatedAt TEXT,
        syncStatus INTEGER DEFAULT 0
      )
    ''');

    // Tenants table
    await db.execute('''
      CREATE TABLE tenants(
        id TEXT PRIMARY KEY,
        firstName TEXT NOT NULL,
        lastName TEXT NOT NULL,
        email TEXT NOT NULL,
        phoneNumber TEXT NOT NULL,
        emergencyContact TEXT,
        emergencyPhone TEXT,
        propertyId TEXT NOT NULL,
        unitNumber TEXT,
        monthlyRent REAL NOT NULL,
        securityDeposit REAL NOT NULL,
        leaseStartDate TEXT NOT NULL,
        leaseEndDate TEXT NOT NULL,
        leaseStatus TEXT NOT NULL,
        createdAt TEXT NOT NULL,
        updatedAt TEXT,
        syncStatus INTEGER DEFAULT 0,
        FOREIGN KEY (propertyId) REFERENCES properties (id)
      )
    ''');

    // Payments table
    await db.execute('''
      CREATE TABLE payments(
        id TEXT PRIMARY KEY,
        tenantId TEXT NOT NULL,
        propertyId TEXT NOT NULL,
        amount REAL NOT NULL,
        paymentType TEXT NOT NULL,
        status TEXT NOT NULL,
        paymentMethod TEXT,
        dueDate TEXT NOT NULL,
        paidDate TEXT,
        transactionId TEXT,
        notes TEXT,
        createdAt TEXT NOT NULL,
        updatedAt TEXT,
        syncStatus INTEGER DEFAULT 0,
        FOREIGN KEY (tenantId) REFERENCES tenants (id),
        FOREIGN KEY (propertyId) REFERENCES properties (id)
      )
    ''');

    // Maintenance requests table
    await db.execute('''
      CREATE TABLE maintenance_requests(
        id TEXT PRIMARY KEY,
        propertyId TEXT NOT NULL,
        tenantId TEXT,
        title TEXT NOT NULL,
        description TEXT NOT NULL,
        category TEXT NOT NULL,
        priority TEXT NOT NULL,
        status TEXT NOT NULL,
        images TEXT,
        estimatedCost REAL,
        actualCost REAL,
        assignedTo TEXT,
        scheduledDate TEXT,
        completedDate TEXT,
        notes TEXT,
        createdAt TEXT NOT NULL,
        updatedAt TEXT,
        syncStatus INTEGER DEFAULT 0,
        FOREIGN KEY (propertyId) REFERENCES properties (id),
        FOREIGN KEY (tenantId) REFERENCES tenants (id)
      )
    ''');

    // Sync queue table for offline changes
    await db.execute('''
      CREATE TABLE sync_queue(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        entityType TEXT NOT NULL,
        entityId TEXT NOT NULL,
        operation TEXT NOT NULL,
        data TEXT NOT NULL,
        createdAt TEXT NOT NULL
      )
    ''');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Handle database upgrades
    if (oldVersion < newVersion) {
      // Add migration logic here
    }
  }

  // Properties CRUD
  Future<int> insertProperty(Property property) async {
    final db = await database;
    final data = _propertyToMap(property);
    data['syncStatus'] = 0; // Pending sync
    return await db.insert('properties', data);
  }

  Future<List<Property>> getProperties() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('properties');
    return maps.map((map) => _mapToProperty(map)).toList();
  }

  Future<Property?> getProperty(String id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'properties',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isEmpty) return null;
    return _mapToProperty(maps.first);
  }

  Future<int> updateProperty(Property property) async {
    final db = await database;
    final data = _propertyToMap(property);
    data['syncStatus'] = 0; // Mark for sync
    return await db.update(
      'properties',
      data,
      where: 'id = ?',
      whereArgs: [property.id],
    );
  }

  Future<int> deleteProperty(String id) async {
    final db = await database;
    return await db.delete(
      'properties',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Tenants CRUD
  Future<int> insertTenant(Tenant tenant) async {
    final db = await database;
    final data = _tenantToMap(tenant);
    data['syncStatus'] = 0;
    return await db.insert('tenants', data);
  }

  Future<List<Tenant>> getTenants() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('tenants');
    return maps.map((map) => _mapToTenant(map)).toList();
  }

  Future<List<Tenant>> getTenantsByProperty(String propertyId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'tenants',
      where: 'propertyId = ?',
      whereArgs: [propertyId],
    );
    return maps.map((map) => _mapToTenant(map)).toList();
  }

  Future<int> updateTenant(Tenant tenant) async {
    final db = await database;
    final data = _tenantToMap(tenant);
    data['syncStatus'] = 0;
    return await db.update(
      'tenants',
      data,
      where: 'id = ?',
      whereArgs: [tenant.id],
    );
  }

  Future<int> deleteTenant(String id) async {
    final db = await database;
    return await db.delete(
      'tenants',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Sync queue operations
  Future<void> addToSyncQueue(String entityType, String entityId, String operation, String data) async {
    final db = await database;
    await db.insert('sync_queue', {
      'entityType': entityType,
      'entityId': entityId,
      'operation': operation,
      'data': data,
      'createdAt': DateTime.now().toIso8601String(),
    });
  }

  Future<List<Map<String, dynamic>>> getSyncQueue() async {
    final db = await database;
    return await db.query('sync_queue', orderBy: 'id ASC');
  }

  Future<void> clearSyncQueue() async {
    final db = await database;
    await db.delete('sync_queue');
  }

  Future<void> removeSyncQueueItem(int id) async {
    final db = await database;
    await db.delete('sync_queue', where: 'id = ?', whereArgs: [id]);
  }

  // Helper methods to convert between models and maps
  Map<String, dynamic> _propertyToMap(Property property) {
    return {
      'id': property.id,
      'name': property.name,
      'address': property.address,
      'city': property.city,
      'state': property.state,
      'zipCode': property.zipCode,
      'propertyType': property.propertyType,
      'numberOfUnits': property.numberOfUnits,
      'squareFeet': property.squareFeet,
      'bedrooms': property.bedrooms,
      'bathrooms': property.bathrooms,
      'monthlyRent': property.monthlyRent,
      'description': property.description,
      'images': property.images.join(','),
      'ownerId': property.ownerId,
      'isOccupied': property.isOccupied ? 1 : 0,
      'createdAt': property.createdAt.toIso8601String(),
      'updatedAt': property.updatedAt?.toIso8601String(),
    };
  }

  Property _mapToProperty(Map<String, dynamic> map) {
    return Property(
      id: map['id'],
      name: map['name'],
      address: map['address'],
      city: map['city'],
      state: map['state'],
      zipCode: map['zipCode'],
      propertyType: map['propertyType'],
      numberOfUnits: map['numberOfUnits'],
      squareFeet: map['squareFeet'],
      bedrooms: map['bedrooms'],
      bathrooms: map['bathrooms'],
      monthlyRent: map['monthlyRent'],
      description: map['description'],
      images: map['images'] != null && map['images'].toString().isNotEmpty
          ? map['images'].toString().split(',')
          : [],
      ownerId: map['ownerId'],
      isOccupied: map['isOccupied'] == 1,
      createdAt: DateTime.parse(map['createdAt']),
      updatedAt: map['updatedAt'] != null ? DateTime.parse(map['updatedAt']) : null,
    );
  }

  Map<String, dynamic> _tenantToMap(Tenant tenant) {
    return {
      'id': tenant.id,
      'firstName': tenant.firstName,
      'lastName': tenant.lastName,
      'email': tenant.email,
      'phoneNumber': tenant.phoneNumber,
      'emergencyContact': tenant.emergencyContact,
      'emergencyPhone': tenant.emergencyPhone,
      'propertyId': tenant.propertyId,
      'unitNumber': tenant.unitNumber,
      'monthlyRent': tenant.monthlyRent,
      'securityDeposit': tenant.securityDeposit,
      'leaseStartDate': tenant.leaseStartDate.toIso8601String(),
      'leaseEndDate': tenant.leaseEndDate.toIso8601String(),
      'leaseStatus': tenant.leaseStatus,
      'createdAt': tenant.createdAt.toIso8601String(),
      'updatedAt': tenant.updatedAt?.toIso8601String(),
    };
  }

  Tenant _mapToTenant(Map<String, dynamic> map) {
    return Tenant(
      id: map['id'],
      firstName: map['firstName'],
      lastName: map['lastName'],
      email: map['email'],
      phoneNumber: map['phoneNumber'],
      emergencyContact: map['emergencyContact'],
      emergencyPhone: map['emergencyPhone'],
      propertyId: map['propertyId'],
      unitNumber: map['unitNumber'],
      monthlyRent: map['monthlyRent'],
      securityDeposit: map['securityDeposit'],
      leaseStartDate: DateTime.parse(map['leaseStartDate']),
      leaseEndDate: DateTime.parse(map['leaseEndDate']),
      leaseStatus: map['leaseStatus'],
      createdAt: DateTime.parse(map['createdAt']),
      updatedAt: map['updatedAt'] != null ? DateTime.parse(map['updatedAt']) : null,
    );
  }

  // Clear all data (for logout or reset)
  Future<void> clearAllData() async {
    final db = await database;
    await db.delete('properties');
    await db.delete('tenants');
    await db.delete('payments');
    await db.delete('maintenance_requests');
    await db.delete('sync_queue');
  }

  // Close database
  Future<void> close() async {
    final db = await database;
    await db.close();
  }
}
