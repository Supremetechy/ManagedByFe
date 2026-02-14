class Tenant {
  final String id;
  final String firstName;
  final String lastName;
  final String email;
  final String phoneNumber;
  final String? emergencyContact;
  final String? emergencyPhone;
  final String propertyId;
  final String? unitNumber;
  final double monthlyRent;
  final double securityDeposit;
  final DateTime leaseStartDate;
  final DateTime leaseEndDate;
  final String leaseStatus;
  final DateTime createdAt;
  final DateTime? updatedAt;

  Tenant({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phoneNumber,
    this.emergencyContact,
    this.emergencyPhone,
    required this.propertyId,
    this.unitNumber,
    required this.monthlyRent,
    required this.securityDeposit,
    required this.leaseStartDate,
    required this.leaseEndDate,
    required this.leaseStatus,
    required this.createdAt,
    this.updatedAt,
  });

  String get fullName => '$firstName $lastName';
  
  bool get isLeaseActive => leaseStatus == 'Active';
  
  int get daysUntilLeaseExpiry {
    return leaseEndDate.difference(DateTime.now()).inDays;
  }

  factory Tenant.fromJson(Map<String, dynamic> json) {
    return Tenant(
      id: json['id'] as String,
      firstName: json['firstName'] as String,
      lastName: json['lastName'] as String,
      email: json['email'] as String,
      phoneNumber: json['phoneNumber'] as String,
      emergencyContact: json['emergencyContact'] as String?,
      emergencyPhone: json['emergencyPhone'] as String?,
      propertyId: json['propertyId'] as String,
      unitNumber: json['unitNumber'] as String?,
      monthlyRent: (json['monthlyRent'] as num).toDouble(),
      securityDeposit: (json['securityDeposit'] as num).toDouble(),
      leaseStartDate: DateTime.parse(json['leaseStartDate'] as String),
      leaseEndDate: DateTime.parse(json['leaseEndDate'] as String),
      leaseStatus: json['leaseStatus'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: json['updatedAt'] != null 
          ? DateTime.parse(json['updatedAt'] as String) 
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'phoneNumber': phoneNumber,
      'emergencyContact': emergencyContact,
      'emergencyPhone': emergencyPhone,
      'propertyId': propertyId,
      'unitNumber': unitNumber,
      'monthlyRent': monthlyRent,
      'securityDeposit': securityDeposit,
      'leaseStartDate': leaseStartDate.toIso8601String(),
      'leaseEndDate': leaseEndDate.toIso8601String(),
      'leaseStatus': leaseStatus,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }
}
