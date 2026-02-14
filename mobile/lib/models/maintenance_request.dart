class MaintenanceRequest {
  final String id;
  final String propertyId;
  final String? tenantId;
  final String title;
  final String description;
  final String category; // 'Plumbing', 'Electrical', 'HVAC', 'Appliances', 'Other'
  final String priority; // 'Low', 'Medium', 'High', 'Urgent'
  final String status; // 'Pending', 'In Progress', 'Completed', 'Cancelled'
  final List<String> images;
  final double? estimatedCost;
  final double? actualCost;
  final String? assignedTo;
  final DateTime? scheduledDate;
  final DateTime? completedDate;
  final String? notes;
  final DateTime createdAt;
  final DateTime? updatedAt;

  MaintenanceRequest({
    required this.id,
    required this.propertyId,
    this.tenantId,
    required this.title,
    required this.description,
    required this.category,
    required this.priority,
    required this.status,
    this.images = const [],
    this.estimatedCost,
    this.actualCost,
    this.assignedTo,
    this.scheduledDate,
    this.completedDate,
    this.notes,
    required this.createdAt,
    this.updatedAt,
  });

  bool get isCompleted => status == 'Completed';
  bool get isPending => status == 'Pending';
  bool get isInProgress => status == 'In Progress';

  factory MaintenanceRequest.fromJson(Map<String, dynamic> json) {
    return MaintenanceRequest(
      id: json['id'] as String,
      propertyId: json['propertyId'] as String,
      tenantId: json['tenantId'] as String?,
      title: json['title'] as String,
      description: json['description'] as String,
      category: json['category'] as String,
      priority: json['priority'] as String,
      status: json['status'] as String,
      images: (json['images'] as List<dynamic>?)?.cast<String>() ?? [],
      estimatedCost: json['estimatedCost']?.toDouble(),
      actualCost: json['actualCost']?.toDouble(),
      assignedTo: json['assignedTo'] as String?,
      scheduledDate: json['scheduledDate'] != null 
          ? DateTime.parse(json['scheduledDate'] as String) 
          : null,
      completedDate: json['completedDate'] != null 
          ? DateTime.parse(json['completedDate'] as String) 
          : null,
      notes: json['notes'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: json['updatedAt'] != null 
          ? DateTime.parse(json['updatedAt'] as String) 
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'propertyId': propertyId,
      'tenantId': tenantId,
      'title': title,
      'description': description,
      'category': category,
      'priority': priority,
      'status': status,
      'images': images,
      'estimatedCost': estimatedCost,
      'actualCost': actualCost,
      'assignedTo': assignedTo,
      'scheduledDate': scheduledDate?.toIso8601String(),
      'completedDate': completedDate?.toIso8601String(),
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }
}
