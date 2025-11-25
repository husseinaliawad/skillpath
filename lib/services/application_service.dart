import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:skillpath/models/user.dart';
import 'package:skillpath/services/api_client.dart';
import 'package:skillpath/services/notification_service.dart';

class ApplicationService {
  static const String _applicationsKey = 'applications';
  
  static final ApplicationService _instance = ApplicationService._internal();
  factory ApplicationService() => _instance;
  ApplicationService._internal();

  final ApiClient _api = ApiClient.instance();

  Future<void> _migrateTestAssignedStatus() async {
    print('Migration: Starting testAssigned -> readyForTest migration');
    try {
      final applications = await getAllApplications();
      print('Migration: Found ${applications.length} applications');
      bool hasChanges = false;
      
      for (int i = 0; i < applications.length; i++) {
        print('Migration: Checking application ${applications[i].id} with status ${applications[i].status.name}');
        if (applications[i].status == ApplicationStatus.testAssigned) {
          print('Migration: Migrating application ${applications[i].id} from testAssigned to readyForTest');
          applications[i] = applications[i].copyWith(
            status: ApplicationStatus.readyForTest,
            updatedAt: DateTime.now(),
          );
          hasChanges = true;
          
          // Add notification about the migration
          await NotificationService().addNotification(
            contractorId: applications[i].id,
            title: 'Test Booking Available',
            message: 'You can now book a test session from your dashboard to take your certification exam.',
          );
        }
      }
      
      if (hasChanges) {
        await _saveApplications(applications);
        print('Migrated testAssigned status to readyForTest for affected applications');
      }
    } catch (e) {
      print('Error during status migration: $e');
    }
  }

  Future<List<ContractorProfile>?> _fetchApplicationsFromServer() async {
    try {
      final response = await _api.get('/contractors');
      final payload = response is Map<String, dynamic>
          ? (response['data'] as List<dynamic>?) ?? []
          : response as List<dynamic>;
      if (payload.isEmpty) return [];

      final List<ContractorProfile> profiles = [];
      for (final item in payload) {
        if (item is! Map) continue;
        final profile = ContractorProfile.fromMap(Map<String, dynamic>.from(item));
        profiles.add(profile);
      }

      if (profiles.isNotEmpty) {
        await _saveApplications(profiles);
        return profiles;
      }
    } catch (error) {
      print('Application sync failed: $error');
    }
    return null;
  }

  Future<void> _syncApplicationsFromServer() async {
    await _fetchApplicationsFromServer();
  }

  Future<List<ContractorProfile>> getAllApplications() async {  
    final serverApplications = await _fetchApplicationsFromServer();
    if (serverApplications != null && serverApplications.isNotEmpty) {
      return serverApplications;
    }

    final prefs = await SharedPreferences.getInstance();
    final applicationsData = prefs.getString(_applicationsKey) ?? '[]';
    return (json.decode(applicationsData) as List)
        .map((a) => ContractorProfile.fromMap(a))
        .toList();
  }

  Future<ContractorProfile?> getApplicationByUserId(String userId) async {
    final applications = await getAllApplications();
    final matches = applications.where((a) => a.id == userId);
    return matches.isEmpty ? null : matches.first;
  }

  Future<void> createApplication(ContractorProfile profile) async {
    final applications = await getAllApplications();
    applications.add(profile);
    await _saveApplications(applications);
    
    await NotificationService().addNotification(
      contractorId: profile.id,
      title: 'Application Submitted',
      message: 'Your application has been submitted successfully and is under review.',
    );

    try {
      await _api.post('/contractors', body: profile.toApiMap());
    } catch (error) {
      print('Failed to push application to server: $error');
    }
  }

  Future<void> updateApplicationStatus({
    required String applicationId,
    required ApplicationStatus status,
    String? comment,
    String? sadadNumber,
  }) async {
    final applications = await getAllApplications();
    final index = applications.indexWhere((a) => a.id == applicationId);
    
    if (index != -1) {
      final updatedProfile = applications[index].copyWith(
        status: status,
        rejectionComment: comment,
        sadadNumber: sadadNumber,
        updatedAt: DateTime.now(),
      );
      applications[index] = updatedProfile;
      await _saveApplications(applications);
      
      String title;
      String message;
      
      switch (status) {
        case ApplicationStatus.approved:
          title = 'Application Approved';
          message = 'Congratulations! Your application has been approved.';
          break;
        case ApplicationStatus.rejected:
          title = 'Application Rejected';
          message = 'Your application has been rejected. Reason: ${comment ?? 'No reason provided'}';
          break;
        case ApplicationStatus.pendingPayment:
          title = 'Payment Required - SADAD Number Issued';
          message = 'Your SADAD payment number has been issued. Please check your dashboard and complete payment to proceed.';
          break;
        case ApplicationStatus.pendingTrainerVerification:
          title = 'Payment Under Verification';
          message = 'Your payment confirmation has been received and is being verified by the trainer.';
          break;
        case ApplicationStatus.readyForTest:
          title = 'Ready for Test';
          message = 'Payment confirmed! You are now ready to take the certification test.';
          break;

        case ApplicationStatus.passed:
          title = 'Congratulations!';
          message = 'You have passed the certification test! Your certificate is now available for download.';
          break;
        case ApplicationStatus.failed:
          title = 'Test Results';
          message = 'Unfortunately, you did not pass the test. Please contact support for retake options.';
          break;
        case ApplicationStatus.failedEligibleForRebook:
          title = 'Test Results - Retake Available';
          message = 'Unfortunately, you did not pass the test. You can book another test session to retake the exam.';
          break;
        default:
          title = 'Status Update';
          message = 'Your application status has been updated to ${status.name}.';
      }
      
      await NotificationService().addNotification(
        contractorId: applicationId,
        title: title,
        message: message,
      );

      await _updateContractorOnServer(applicationId, {
        'status': status.name,
        if (comment != null) 'rejection_comment': comment,
        if (sadadNumber != null) 'sadad_number': sadadNumber,
      });
    }
  }

  Future<void> resubmitApplication(ContractorProfile updatedProfile) async {
    final applications = await getAllApplications();
    final index = applications.indexWhere((a) => a.id == updatedProfile.id);
    
    if (index != -1) {
      applications[index] = updatedProfile;
      await _saveApplications(applications);
      
      await NotificationService().addNotification(
        contractorId: updatedProfile.id,
        title: 'Application Re-submitted',
        message: 'Your updated application has been submitted successfully and is under review.',
      );

      await _updateContractorOnServer(updatedProfile.id, updatedProfile.toApiMap());
    }
  }

  Future<void> updateContractorSession({
    required String contractorId,
    required String? sessionId,
  }) async {
    final applications = await getAllApplications();
    final index = applications.indexWhere((a) => a.id == contractorId);
    
      if (index != -1) {
        final updatedProfile = applications[index].copyWith(
          bookedSessionId: sessionId,
          updatedAt: DateTime.now(),
        );
        applications[index] = updatedProfile;
        await _saveApplications(applications);
        
        if (sessionId != null) {
          await NotificationService().addNotification(
            contractorId: contractorId,
            title: 'Test Session Booked',
            message: 'You have successfully booked a test session. Check your dashboard for details.',
          );
        }
        await _updateContractorOnServer(contractorId, {
          'booked_session_id': sessionId,
        });
      }
    }

  Future<void> updateContractorTestAttempts({
    required String contractorId,
    required List<String> testAttemptIds,
  }) async {
    final applications = await getAllApplications();
    final index = applications.indexWhere((a) => a.id == contractorId);
    
    if (index != -1) {
      final updatedProfile = applications[index].copyWith(
        testAttemptIds: testAttemptIds,
        updatedAt: DateTime.now(),
      );
      applications[index] = updatedProfile;
      await _saveApplications(applications);
      await _updateContractorOnServer(contractorId, {
        'test_attempt_ids': testAttemptIds,
      });
    }
  }

  Future<void> updateContractorFailedSession({
    required String contractorId,
    required String failedSessionId,
  }) async {
    final applications = await getAllApplications();
    final index = applications.indexWhere((a) => a.id == contractorId);
    
    if (index != -1) {
      final updatedProfile = applications[index].copyWith(
        failedInSessionId: failedSessionId,
        updatedAt: DateTime.now(),
      );
      applications[index] = updatedProfile;
      await _saveApplications(applications);
      await _updateContractorOnServer(contractorId, {
        'failed_in_session_id': failedSessionId,
      });
    }
  }

  Future<void> _updateContractorOnServer(String contractorId, Map<String, dynamic> body) async {
    try {
      await _api.put('/contractors/$contractorId', body: body);
    } catch (error) {
      print('Contractor update failed: $error');
    }
  }

  Future<void> _saveApplications(List<ContractorProfile> applications) async {
    final prefs = await SharedPreferences.getInstance();
    final applicationsJson = applications.map((a) => a.toMap()).toList();
    await prefs.setString(_applicationsKey, json.encode(applicationsJson));
  }

  Future<void> initialize() async {
    print('ApplicationService: Initializing...');
    // Migrate old testAssigned status to readyForTest
    await _migrateTestAssignedStatus();
    await _syncApplicationsFromServer();
    print('ApplicationService: Initialization complete');
  }

  Future<void> _ensureInitialData() async {
    // This method can be used to add initial data if needed
    // Currently not required, but kept for future use
  }

  List<ContractorProfile> filterApplicationsByStatus(List<ContractorProfile> applications, ApplicationStatus status) {
    return applications.where((a) => a.status == status).toList();
  }
}
