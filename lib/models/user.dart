enum UserRole { contractor, trainer, examCreator }

enum CertificationType { solarPowerDesigner, solarPowerInstaller }

extension CertificationTypeExtension on CertificationType {
  String get displayName {
    switch (this) {
      case CertificationType.solarPowerDesigner:
        return 'Solar Power Designer';
      case CertificationType.solarPowerInstaller:
        return 'Solar Power Installer';
    }
  }
}

enum ApplicationStatus {
  submitted,
  rejected,
  approved,
  pendingPayment,
  pendingTrainerVerification,
  readyForTest,
  testAssigned,
  testCompleted,
  passed,
  failed,
  failedEligibleForRebook
}

extension ApplicationStatusExtension on ApplicationStatus {
  String get displayName {
    switch (this) {
      case ApplicationStatus.submitted:
        return 'Submitted';
      case ApplicationStatus.rejected:
        return 'Rejected';
      case ApplicationStatus.approved:
        return 'Approved';
      case ApplicationStatus.pendingPayment:
        return 'Pending Payment';
      case ApplicationStatus.pendingTrainerVerification:
        return 'Pending Trainer Verification';
      case ApplicationStatus.readyForTest:
        return 'Ready for Test';
      case ApplicationStatus.testAssigned:
        return 'Test Assigned';
      case ApplicationStatus.testCompleted:
        return 'Test Completed';
      case ApplicationStatus.passed:
        return 'Passed';
      case ApplicationStatus.failed:
        return 'Failed';
      case ApplicationStatus.failedEligibleForRebook:
        return 'Failed - Eligible for Rebook';
    }
  }
}

class User {
  final String id;
  final String username;
  final UserRole role;
  final String? email;
  
  User({
    required this.id,
    required this.username,
    required this.role,
    this.email,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'username': username,
    'role': role.name,
    if (email != null) 'email': email,
  };

  factory User.fromMap(Map<String, dynamic> map) => User(
    id: map['id']?.toString() ?? '',
    username: map['username'] ?? '',
    role: UserRole.values.firstWhere(
      (r) => r.name == _normalizeRole(map['role'] ?? ''),
      orElse: () => UserRole.contractor,
    ),
    email: map['email'],
  );

  static String _normalizeRole(String rawRole) {
    final normalized = rawRole.replaceAll('_', '').toLowerCase();
    for (final role in UserRole.values) {
      if (role.name.toLowerCase() == normalized) {
        return role.name;
      }
    }
    return UserRole.contractor.name;
  }
}

class ContractorProfile {
  final String id;
  final String name;
  final String idNumber;
  final String phone;
  final String email;
  final CertificationType certificationType;
  final String? profilePhotoPath;
  final List<String> documentPaths;
  final ApplicationStatus status;
  final String? rejectionComment;
  final String? sadadNumber;
  final String? bookedSessionId;
  final List<String> testAttemptIds;
  final String? failedInSessionId; // Track the session where they failed
  final DateTime createdAt;
  final DateTime? updatedAt;

  ContractorProfile({
    required this.id,
    required this.name,
    required this.idNumber,
    required this.phone,
    required this.email,
    required this.certificationType,
    this.profilePhotoPath,
    this.documentPaths = const [],
    this.status = ApplicationStatus.submitted,
    this.rejectionComment,
    this.sadadNumber,
    this.bookedSessionId,
    this.testAttemptIds = const [],
    this.failedInSessionId,
    required this.createdAt,
    this.updatedAt,
  });

  ContractorProfile copyWith({
    String? name,
    String? idNumber,
    String? phone,
    String? email,
    CertificationType? certificationType,
    String? profilePhotoPath,
    List<String>? documentPaths,
    ApplicationStatus? status,
    String? rejectionComment,
    String? sadadNumber,
    String? bookedSessionId,
    List<String>? testAttemptIds,
    String? failedInSessionId,
    DateTime? updatedAt,
  }) => ContractorProfile(
    id: id,
    name: name ?? this.name,
    idNumber: idNumber ?? this.idNumber,
    phone: phone ?? this.phone,
    email: email ?? this.email,
    certificationType: certificationType ?? this.certificationType,
    profilePhotoPath: profilePhotoPath ?? this.profilePhotoPath,
    documentPaths: documentPaths ?? this.documentPaths,
    status: status ?? this.status,
    rejectionComment: rejectionComment ?? this.rejectionComment,
    sadadNumber: sadadNumber ?? this.sadadNumber,
    bookedSessionId: bookedSessionId ?? this.bookedSessionId,
    testAttemptIds: testAttemptIds ?? this.testAttemptIds,
    failedInSessionId: failedInSessionId ?? this.failedInSessionId,
    createdAt: createdAt,
    updatedAt: updatedAt ?? DateTime.now(),
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'idNumber': idNumber,
    'phone': phone,
    'email': email,
    'certificationType': certificationType.name,
    'profilePhotoPath': profilePhotoPath,
    'documentPaths': documentPaths,
    'status': status.name,
    'rejectionComment': rejectionComment,
    'sadadNumber': sadadNumber,
    'bookedSessionId': bookedSessionId,
    'testAttemptIds': testAttemptIds,
    'failedInSessionId': failedInSessionId,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt?.toIso8601String(),
  };

  Map<String, dynamic> toApiMap() => {
    'id': id,
    'name': name,
    'id_number': idNumber,
    'phone': phone,
    'email': email,
    'certification_type': certificationType.name,
    'profile_photo_path': profilePhotoPath,
    'document_paths': documentPaths,
    'status': status.name,
    'rejection_comment': rejectionComment,
    'sadad_number': sadadNumber,
    'booked_session_id': bookedSessionId,
    'test_attempt_ids': testAttemptIds,
    'failed_in_session_id': failedInSessionId,
    'created_at': createdAt.toIso8601String(),
    'updated_at': updatedAt?.toIso8601String(),
  };

  factory ContractorProfile.fromMap(Map<String, dynamic> map) => ContractorProfile(
    id: map['id']?.toString() ?? '',
    name: map['name'] ?? map['full_name'] ?? '',
    idNumber: map['idNumber'] ?? map['id_number'] ?? '',
    phone: map['phone'] ?? '',
    email: map['email'] ?? '',
    certificationType: CertificationType.values.firstWhere(
      (c) => c.name == (map['certificationType'] ?? map['certification_type'] ?? 'solarPowerDesigner'),
    ),
    profilePhotoPath: map['profilePhotoPath'] ?? map['profile_photo_path'],
    documentPaths: List<String>.from(map['documentPaths'] ?? map['document_paths'] ?? []),
    status: ApplicationStatus.values.firstWhere(
      (s) => s.name == (map['status'] ?? map['application_status'] ?? 'submitted'),
      orElse: () => ApplicationStatus.submitted,
    ),
    rejectionComment: map['rejectionComment'] ?? map['rejection_comment'],
    sadadNumber: map['sadadNumber'] ?? map['sadad_number'],
    bookedSessionId: map['bookedSessionId'] ?? map['booked_session_id'],
    testAttemptIds: List<String>.from(map['testAttemptIds'] ?? map['test_attempt_ids'] ?? []),
    failedInSessionId: map['failedInSessionId'] ?? map['failed_in_session_id'],
    createdAt: DateTime.parse(
      map['createdAt'] ?? map['created_at'] ?? DateTime.now().toIso8601String(),
    ),
    updatedAt: map['updatedAt'] != null
        ? DateTime.parse(map['updatedAt'])
        : map['updated_at'] != null
            ? DateTime.parse(map['updated_at'])
            : null,
  );
}
