class AppNotification {
  final String id;
  final String contractorId;
  final String title;
  final String message;
  final DateTime createdAt;
  final bool isRead;
  final DateTime? readAt;

  AppNotification({
    required this.id,
    required this.contractorId,
    required this.title,
    required this.message,
    required this.createdAt,
    bool? isRead,
    this.readAt,
  }) : isRead = isRead ?? (readAt != null);

  AppNotification copyWith({
    bool? isRead,
    DateTime? readAt,
  }) => AppNotification(
    id: id,
    contractorId: contractorId,
    title: title,
    message: message,
    createdAt: createdAt,
    isRead: isRead ?? this.isRead,
    readAt: readAt ?? this.readAt,
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'contractorId': contractorId,
    'contractor_profile_id': contractorId,
    'title': title,
    'body': message,
    'message': message,
    'createdAt': createdAt.toIso8601String(),
    'created_at': createdAt.toIso8601String(),
    'isRead': isRead,
    'readAt': readAt?.toIso8601String(),
    'read_at': readAt?.toIso8601String(),
  };

  factory AppNotification.fromMap(Map<String, dynamic> map) {
    final readAtRaw = map['readAt'] ?? map['read_at'];
    final readAt = readAtRaw != null ? DateTime.parse(readAtRaw) : null;
    return AppNotification(
      id: map['id']?.toString() ?? '',
      contractorId: map['contractorId'] ?? map['contractor_profile_id'] ?? '',
      title: map['title'] ?? '',
      message: map['message'] ?? map['body'] ?? '',
      createdAt: DateTime.parse(map['createdAt'] ?? map['created_at'] ?? DateTime.now().toIso8601String()),
      isRead: map['isRead'] ?? (readAt != null),
      readAt: readAt,
    );
  }
}
