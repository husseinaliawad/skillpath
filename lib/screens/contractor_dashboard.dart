import 'dart:async';
import 'package:flutter/material.dart';
import 'package:skillpath/models/user.dart';
import 'package:skillpath/models/notification.dart';
import 'package:skillpath/models/test.dart';
import 'package:skillpath/services/auth_service.dart';
import 'package:skillpath/services/application_service.dart';
import 'package:skillpath/services/notification_service.dart';
import 'package:skillpath/services/test_service.dart';
import 'package:skillpath/services/online_course_service.dart';
import 'package:skillpath/screens/online_course_screen.dart';
import 'package:skillpath/models/online_course.dart';
import 'package:skillpath/screens/login_screen.dart';
import 'package:skillpath/screens/test_screen.dart';
import 'package:skillpath/screens/certificate_view_screen.dart';
import 'package:skillpath/screens/registration_screen.dart';
import 'package:skillpath/screens/online_course_screen.dart';

class ContractorDashboard extends StatefulWidget {
  const ContractorDashboard({super.key});

  @override
  State<ContractorDashboard> createState() => _ContractorDashboardState();
}

class _ContractorDashboardState extends State<ContractorDashboard> {
  ContractorProfile? _profile;
  List<AppNotification> _notifications = [];
  List<OnlineCourse> _onlineCourses = [];
  bool _isLoading = true;
  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    _loadData();
    _loadOnlineCourses();
    _startRefreshTimer();
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  void _startRefreshTimer() {
    // Refresh every minute to check if test time has arrived
    _refreshTimer = Timer.periodic(const Duration(minutes: 1), (timer) {
      if (mounted) {
        setState(() {}); // Trigger rebuild to check test time
      }
    });
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);

    final userId = AuthService().currentUser?.id;
    if (userId != null) {
      print('DEBUG: Current user ID: $userId');

      // Debug: Get all applications to see what's stored
      final allApplications = await ApplicationService().getAllApplications();
      print(
          'DEBUG: All applications: ${allApplications.map((a) => 'ID: ${a.id}, Status: ${a.status.name}').toList()}');

      // Check if we have a profile with current user ID  
      var profile = await ApplicationService().getApplicationByUserId(userId);
      final notifications =
          await NotificationService().getNotifications(userId);

      print(
          'DEBUG: Found profile: ${profile?.id}, Status: ${profile?.status.name}');
      print('DEBUG: Profile SADAD number: [${profile?.sadadNumber}');

      // Migrate legacy testAssigned status to readyForTest
      if (profile?.status == ApplicationStatus.testAssigned) {
        print(
            'DEBUG: Migrating testAssigned to readyForTest for ${profile?.id}');
        await ApplicationService().updateApplicationStatus(
          applicationId: profile!.id,
          status: ApplicationStatus.readyForTest,
        );
        profile = await ApplicationService().getApplicationByUserId(userId);
        print('DEBUG: Migration complete, new status: ${profile?.status.name}');
      }

      setState(() {
        _profile = profile;
        _notifications = notifications;
        _isLoading = false;
      });
    }
  }

  Future<void> _loadOnlineCourses() async {
    await OnlineCourseService.instance.initialize();
    if (mounted) {
      setState(() {
        _onlineCourses = OnlineCourseService.instance.getAllCourses();
      });
    }
  }

  Future<void> _logout() async {
    await AuthService().logout();
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
    );
  }

  String _getStatusText(ApplicationStatus status) {
    switch (status) {
      case ApplicationStatus.submitted:
        return 'Application Under Review';
      case ApplicationStatus.rejected:
        return 'Application Rejected';
      case ApplicationStatus.approved:
        return 'Application Approved - Payment Required';
      case ApplicationStatus.pendingPayment:
        return _profile?.sadadNumber != null 
            ? 'Payment Pending - Complete Your Payment'
            : 'Payment Setup in Progress - Trainer Preparing Invoice';
      case ApplicationStatus.pendingTrainerVerification:
        return 'Payment Under Verification';
      case ApplicationStatus.readyForTest:
        return 'Ready for Test - Book Your Session';
      case ApplicationStatus.testAssigned:
        return 'Test Assigned - Complete Your Assessment';
      case ApplicationStatus.testCompleted:
        return 'Test Completed - Results Pending';
      case ApplicationStatus.passed:
        return 'Congratulations! You Passed - Certificate Available';
      case ApplicationStatus.failed:
        return 'Test Failed - Retake Required';
      case ApplicationStatus.failedEligibleForRebook:
        return 'Eligible for Retake - Book New Session';
    }
  }

  Color _getStatusColor(ApplicationStatus status) {
    switch (status) {
      case ApplicationStatus.submitted:
        return Colors.blue;
      case ApplicationStatus.rejected:
      case ApplicationStatus.failed:
        return Colors.red;
      case ApplicationStatus.failedEligibleForRebook:
        return Colors.orange;
      case ApplicationStatus.approved:
      case ApplicationStatus.passed:
        return Colors.green;
      case ApplicationStatus.pendingPayment:
      case ApplicationStatus.pendingTrainerVerification:
      case ApplicationStatus.readyForTest:
        return Colors.orange;
      case ApplicationStatus.testCompleted:
        return Colors.purple;
      case ApplicationStatus.testAssigned:
        return Colors.orange; // Legacy status - migrated to readyForTest
    }
  }

  Widget _buildModernApplicationStatusCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF184492).withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF184492),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.person,
                    color: Colors.white,
                    size: 16,
                  ),
                ),
                const SizedBox(width: 12),
                const Text(
                  'Application Status',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF184492),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: const Color(0xFF184492).withValues(alpha: 0.1),
                  child: const Icon(
                    Icons.person,
                    size: 24,
                    color: Color(0xFF184492),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _profile?.name ?? 'Loading...',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _profile?.certificationType.displayName ?? '',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text(
                  _profile?.status != null ? _getStatusText(_profile!.status) : 'Loading...',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF184492),
                  ),
                ),
              ),
            ),
            if (_profile?.status == ApplicationStatus.rejected && _profile?.rejectionComment != null) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.red.withValues(alpha: 0.05),
                  border: Border.all(color: Colors.red.withValues(alpha: 0.2)),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Rejection Comments:',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.red[700],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _profile?.rejectionComment ?? '',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.red[600],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildCurrentCertificatesCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF184492).withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.green,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.card_membership,
                    color: Colors.white,
                    size: 16,
                  ),
                ),
                const SizedBox(width: 12),
                const Text(
                  'Current Certificates',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF184492),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            if (_profile?.status == ApplicationStatus.passed) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border:
                      Border.all(color: Colors.green.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.verified, color: Colors.green, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _profile!.certificationType.displayName,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                          Text(
                            'Certified',
                            style: TextStyle(
                              color: Colors.green[700],
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ] else ...[
              Center(
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Icon(
                        Icons.workspace_premium,
                        color: Colors.grey[400],
                        size: 24,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'No certificates yet',
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      'Complete your certification',
                      style: TextStyle(
                        color: Colors.grey[500],
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildRegisterNewCertificateCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.orange[600],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.add,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                SizedBox(width: 16),
                Text(
                  'Start a New Certification',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            SizedBox(height: 16),
            Text(
              'Start your certification journey',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
            SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  // Navigate to registration
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => RegistrationScreen(),
                    ),
                  );
                },
                icon: Icon(Icons.add),
                label: Text('Start New Certification'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange[600],
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBrowseTrainingCard() {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => OnlineCourseScreen(contractorId: _profile!.id),
          ),
        );
      },
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.blue[600],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.school,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                  SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      'Browse Training',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.arrow_forward_ios,
                    color: Colors.grey[400],
                    size: 16,
                  ),
                ],
              ),
              SizedBox(height: 20),
              // Show available course names
              _buildCourseItem('Solar Panel Installation Safety', Icons.solar_power),
              SizedBox(height: 12),
              _buildCourseItem('OSHA 10-Hour Construction Safety', Icons.security),
              SizedBox(height: 12),
              _buildCourseItem('Electrical Systems & Wiring', Icons.electrical_services),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCourseItem(String courseName, IconData icon) {
    return Row(
      children: [
        Container(
          padding: EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: Colors.blue[50],
            borderRadius: BorderRadius.circular(6),
          ),
          child: Icon(
            icon,
            color: Colors.blue[600],
            size: 16,
          ),
        ),
        SizedBox(width: 12),
        Expanded(
          child: Text(
            courseName,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Colors.grey[800],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTestHistoryCard() {
    if (_profile == null || _profile!.testAttemptIds.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF184492).withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(24),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.orange,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.history,
                    color: Colors.white,
                    size: 16,
                  ),
                ),
                const SizedBox(width: 12),
                const Text(
                  'Test History',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF184492),
                  ),
                ),
              ],
            ),
          ),
          FutureBuilder<List<TestResult>>(
            future: TestService().getContractorTestResults(_profile!.id),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()),
                );
              }

              final results = snapshot.data!;
              if (results.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: Text('No test history available')),
                );
              }

              return ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.only(bottom: 16),
                itemCount: results.length,
                separatorBuilder: (context, index) => Divider(
                  height: 1,
                  color: Colors.grey[200],
                  indent: 24,
                  endIndent: 24,
                ),
                itemBuilder: (context, index) {
                  final result = results[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 12),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: result.passed ? Colors.green : Colors.red,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Center(
                            child: Text(
                              '${index + 1}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    result.passed ? 'Passed' : 'Failed',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: result.passed
                                          ? Colors.green
                                          : Colors.red,
                                      fontSize: 14,
                                    ),
                                  ),
                                  const Spacer(),
                                  Text(
                                    '${result.percentage.toStringAsFixed(1)}%',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: result.passed
                                          ? Colors.green
                                          : Colors.red,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Score: ${result.score}/${result.totalQuestions}',
                                style: TextStyle(
                                  color: Colors.grey[600],
                                  fontSize: 12,
                                ),
                              ),
                              Text(
                                '${result.completedAt.day}/${result.completedAt.month}/${result.completedAt.year}',
                                style: TextStyle(
                                  color: Colors.grey[500],
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationsCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF184492).withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(24),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF184492),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.notifications,
                    color: Colors.white,
                    size: 16,
                  ),
                ),
                const SizedBox(width: 12),
                const Text(
                  'Notifications',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF184492),
                  ),
                ),
                const Spacer(),
                if (_notifications.where((n) => !n.isRead).isNotEmpty)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${_notifications.where((n) => !n.isRead).length}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (_notifications.isEmpty)
            Padding(
              padding: const EdgeInsets.all(40),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Icon(
                      Icons.notifications_none,
                      size: 32,
                      color: Colors.grey[400],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No notifications yet',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    'We\'ll notify you about important updates',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[500],
                    ),
                  ),
                ],
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.only(bottom: 16),
              itemCount: _notifications.take(3).length,
              separatorBuilder: (context, index) => Divider(
                height: 1,
                color: Colors.grey[200],
                indent: 24,
                endIndent: 24,
              ),
              itemBuilder: (context, index) {
                final notification = _notifications[index];
                return Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () async {
                      if (!notification.isRead) {
                        await NotificationService().markAsRead(notification.id);
                        _loadData();
                      }
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 24, vertical: 16),
                      child: Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: notification.isRead
                                  ? Colors.grey[300]
                                  : const Color(0xFF184492),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Icon(
                              Icons.info_outline,
                              color: notification.isRead
                                  ? Colors.grey[600]
                                  : Colors.white,
                              size: 18,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  notification.title,
                                  style: TextStyle(
                                    fontWeight: notification.isRead
                                        ? FontWeight.w500
                                        : FontWeight.bold,
                                    fontSize: 14,
                                    color: const Color(0xFF184492),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  notification.message,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: Colors.grey[600],
                                    fontSize: 12,
                                    height: 1.3,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (!notification.isRead)
                            Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: Color(0xFF184492),
                                shape: BoxShape.circle,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _buildModernStatusCard() {
    if (_profile == null) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: const Center(
          child: Text(
            'No application found. Please contact support.',
            style: TextStyle(fontSize: 16, color: Colors.grey),
          ),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.white, Color(0xFFF8F9FA)],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF184492).withValues(alpha: 0.1),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with title
            Container(
              margin: const EdgeInsets.only(bottom: 20),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF184492), Color(0xFF2E5A8A)],
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.person_outline,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    'Application Status',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF184492),
                    ),
                  ),
                ],
              ),
            ),

            // Profile Information
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF184492).withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: const Color(0xFF184492).withValues(alpha: 0.1),
                ),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF184492), Color(0xFF4A73A8)],
                          ),
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: const Icon(
                          Icons.account_circle,
                          color: Colors.white,
                          size: 32,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _profile!.name,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF184492),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.grey[100],
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                'ID: ${_profile!.idNumber}',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.grey[700],
                                  fontFamily: 'monospace',
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Icon(
                                  Icons.verified_user,
                                  size: 16,
                                  color: Colors.grey[600],
                                ),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    _profile!.certificationType.displayName,
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.grey[600],
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Status Badge
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          _getStatusColor(_profile!.status),
                          _getStatusColor(_profile!.status)
                              .withValues(alpha: 0.8),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(25),
                      boxShadow: [
                        BoxShadow(
                          color: _getStatusColor(_profile!.status)
                              .withValues(alpha: 0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          _getStatusIcon(_profile!.status),
                          color: Colors.white,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _getStatusText(_profile!.status),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Rejection Comment
            if (_profile!.rejectionComment != null) ...[
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.red.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.red.withValues(alpha: 0.2)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.warning,
                            color: Colors.white,
                            size: 16,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'Rejection Comment',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.red,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _profile!.rejectionComment!,
                      style: TextStyle(
                        color: Colors.red[700],
                        fontSize: 14,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // SADAD Payment Information
            if (_profile!.sadadNumber != null) ...[
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.green.withValues(alpha: 0.1),
                      Colors.green.withValues(alpha: 0.05),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border:
                      Border.all(color: Colors.green.withValues(alpha: 0.3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.green,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.payment,
                            color: Colors.white,
                            size: 18,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Text(
                          'SADAD Payment Number',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: Colors.green,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: Colors.green.withValues(alpha: 0.2)),
                      ),
                      child: Column(
                        children: [
                          Text(
                            _profile!.sadadNumber!,
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.green[700],
                              fontFamily: 'monospace',
                              letterSpacing: 2,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Use this number for payment processing',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.green[600],
                              fontStyle: FontStyle.italic,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  IconData _getStatusIcon(ApplicationStatus status) {
    switch (status) {
      case ApplicationStatus.submitted:
        return Icons.pending;
      case ApplicationStatus.rejected:
      case ApplicationStatus.failed:
        return Icons.cancel;
      case ApplicationStatus.failedEligibleForRebook:
        return Icons.refresh;
      case ApplicationStatus.approved:
      case ApplicationStatus.passed:
        return Icons.check_circle;
      case ApplicationStatus.pendingPayment:
        return Icons.payment;
      case ApplicationStatus.pendingTrainerVerification:
        return Icons.hourglass_empty;
      case ApplicationStatus.readyForTest:
        return Icons.quiz;
      case ApplicationStatus.testCompleted:
        return Icons.assignment_turned_in;
      case ApplicationStatus.testAssigned:
        return Icons.quiz;
    }
  }

  Future<void> _confirmPayment() async {
    try {
      await ApplicationService().updateApplicationStatus(
        applicationId: _profile!.id,
        status: ApplicationStatus.pendingTrainerVerification,
      );

      // Add notification
      await NotificationService().addNotification(
        contractorId: _profile!.id,
        title: 'Payment Confirmed',
        message:
            'Your payment confirmation has been submitted and is under trainer verification.',
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Payment confirmation submitted successfully!'),
          backgroundColor: Colors.green,
        ),
      );

      _loadData(); // Refresh data
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error confirming payment: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _showTestSessionsDialog() async {
    final allAvailableSessions = await TestService().getAvailableTestSessions();

    // Filter out sessions based on re-booking restrictions
    List<TestSession> availableSessions = allAvailableSessions;

    // If contractor has failed status, apply re-booking restrictions
    if (_profile?.status == ApplicationStatus.failedEligibleForRebook &&
        _profile?.failedInSessionId != null) {
      final failedSessionId = _profile!.failedInSessionId!;

      // Get the session they failed in to get the failure time
      final failedSession = await TestService().getAllTestSessions().then(
          (sessions) =>
              sessions.where((s) => s.id == failedSessionId).firstOrNull);

      if (failedSession != null) {
        // Only allow booking in sessions created after their failure
        // We use the createdAt timestamp to determine session creation order
        availableSessions = allAvailableSessions.where((session) {
          // Exclude the exact session they failed in
          if (session.id == failedSessionId) return false;

          // Only allow sessions created after the session they failed in
          return session.createdAt.isAfter(failedSession.createdAt);
        }).toList();
      }
    }

    if (!mounted) return;

    if (availableSessions.isEmpty) {
      String message;
      String title;

      if (_profile?.status == ApplicationStatus.failedEligibleForRebook &&
          _profile?.failedInSessionId != null) {
        title = 'No New Test Sessions Available';
        message =
            'You can only book test sessions that were created after your previous attempt. Please wait for the trainer to create new sessions, or contact support for assistance.';
      } else {
        title = 'No Available Sessions';
        message =
            'There are currently no test sessions available. Please check back later or contact support.';
      }

      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK'),
            ),
          ],
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) => Dialog(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 500, maxHeight: 600),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const Icon(Icons.event_available),
                    const SizedBox(width: 8),
                    const Text('Available Test Sessions',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                    const Spacer(),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: availableSessions.length,
                  itemBuilder: (context, index) {
                    final session = availableSessions[index];
                    return Card(
                      margin: const EdgeInsets.all(8),
                      child: ListTile(
                        leading: const Icon(Icons.calendar_today,
                            color: Colors.blue),
                        title: Text(
                          '${session.dateTime.day}/${session.dateTime.month}/${session.dateTime.year}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                                'Time: ${session.dateTime.hour.toString().padLeft(2, '0')}:${session.dateTime.minute.toString().padLeft(2, '0')}'),
                            Text(
                                'Available slots: ${session.availableSlots}/${session.maxAttendees}'),
                          ],
                        ),
                        trailing: ElevatedButton(
                          onPressed: () => _bookTestSession(session),
                          child: const Text('Book'),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _bookTestSession(TestSession session) async {
    try {
      final success = await TestService().bookTestSession(
        sessionId: session.id,
        contractorId: _profile!.id,
      );

      if (success) {
        // Update contractor profile with booked session
        await ApplicationService().updateContractorSession(
          contractorId: _profile!.id,
          sessionId: session.id,
        );

        if (!mounted) return;
        Navigator.pop(context); // Close dialog

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Test session booked successfully!'),
            backgroundColor: Colors.green,
          ),
        );

        _loadData(); // Refresh data
      } else {
        throw Exception(
            'Failed to book session - it might be full or you already have a booking');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error booking session: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Widget _buildActionButtons() {
    final status = _profile?.status;
    if (status == null) return const SizedBox.shrink();

    // Debug print to see status
    print('DEBUG: Current status for action buttons: ${status.name}');
    print('DEBUG: Has SADAD number: ${_profile?.sadadNumber != null}');
    print('DEBUG: SADAD number value: ${_profile?.sadadNumber}');

    return Column(
      children: [
        if (status == ApplicationStatus.pendingPayment &&
            _profile?.sadadNumber != null) ...[
          _buildModernActionCard(
            icon: Icons.payment,
            iconColor: Colors.green,
            title: 'Confirm Payment',
            subtitle: 'Click here after completing your payment',
            gradientColors: [Colors.green, Colors.green[700]!],
            onTap: () async {
              // Show confirmation dialog
              final confirm = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                  title: const Text('Confirm Payment'),
                  content: const Text(
                    'Please confirm that you have completed the payment using the SADAD number provided. '
                    'Your payment will be verified by the trainer.',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text('Cancel'),
                    ),
                    ElevatedButton(
                      onPressed: () => Navigator.pop(context, true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8)),
                      ),
                      child: const Text('Confirm Payment'),
                    ),
                  ],
                ),
              );

              if (confirm == true) {
                _confirmPayment();
              }
            },
          ),
        ],
        if ((status == ApplicationStatus.readyForTest ||
                status == ApplicationStatus.failedEligibleForRebook) &&
            _profile?.bookedSessionId == null) ...[
          _buildModernActionCard(
            icon: Icons.event_available,
            iconColor: Colors.blue,
            title: 'Book Test Session',
            subtitle: 'Select a test session to attend',
            gradientColors: [Colors.blue, Colors.blue[700]!],
            onTap: () => _showTestSessionsDialog(),
          ),
        ],
        if ((status == ApplicationStatus.readyForTest ||
                status == ApplicationStatus.failedEligibleForRebook) &&
            _profile?.bookedSessionId != null) ...[
          FutureBuilder<TestSession?>(
            future: TestService().getAllTestSessions().then((sessions) =>
                sessions
                    .where((s) => s.id == _profile!.bookedSessionId)
                    .firstOrNull),
            builder: (context, snapshot) {
              if (!snapshot.hasData) return const SizedBox.shrink();
              final session = snapshot.data!;
              final now = DateTime.now();
              final isTestTime = now.isAfter(session.dateTime) ||
                  now.isAtSameMomentAs(session.dateTime);

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF184492).withValues(alpha: 0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: isTestTime
                                    ? [Colors.green, Colors.green[700]!]
                                    : [Colors.orange, Colors.orange[700]!],
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              isTestTime ? Icons.quiz : Icons.schedule,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  isTestTime
                                      ? 'Test Available Now'
                                      : 'Test Session Booked',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF184492),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${session.dateTime.day}/${session.dateTime.month}/${session.dateTime.year} '
                                  'at ${session.dateTime.hour.toString().padLeft(2, '0')}:'
                                  '${session.dateTime.minute.toString().padLeft(2, '0')}',
                                  style: TextStyle(
                                    color: Colors.grey[600],
                                    fontSize: 14,
                                  ),
                                ),
                                if (!isTestTime) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    'Test will be available at the scheduled time',
                                    style: TextStyle(
                                      color: Colors.orange[600],
                                      fontSize: 12,
                                      fontStyle: FontStyle.italic,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: isTestTime
                              ? () async {
                                  final result = await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => TestScreen(
                                          contractorId: _profile!.id),
                                    ),
                                  );
                                  if (result == true) {
                                    _loadData(); // Refresh data after test completion
                                  }
                                }
                              : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isTestTime
                                ? const Color(0xFF184492)
                                : Colors.grey[300],
                            foregroundColor:
                                isTestTime ? Colors.white : Colors.grey[600],
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                            elevation: isTestTime ? 4 : 0,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.play_arrow,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              const Text(
                                'Take Test',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
        if (status == ApplicationStatus.passed) ...[
          _buildModernActionCard(
            icon: Icons.card_membership,
            iconColor: Colors.green,
            title: 'Download Certificate',
            subtitle: 'Your certification is ready',
            gradientColors: [Colors.green, Colors.green[700]!],
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => CertificateViewScreen(
                    contractorId: _profile!.id,
                  ),
                ),
              );
            },
          ),
        ],
        if (status == ApplicationStatus.rejected) ...[
          _buildModernActionCard(
            icon: Icons.refresh,
            iconColor: Colors.orange,
            title: 'Re-Apply',
            subtitle: 'Submit a new application with updated information',
            gradientColors: [Colors.orange, Colors.orange[700]!],
            onTap: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => RegistrationScreen(
                    isReApplication: true,
                    existingProfile: _profile!,
                  ),
                ),
              );
              if (result == true) {
                _loadData(); // Refresh data after re-application
              }
            },
          ),
        ],
      ],
    );
  }

  Widget _buildModernActionCard({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required List<Color> gradientColors,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: gradientColors[0].withValues(alpha: 0.2),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: gradientColors),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    icon,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF184492),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: gradientColors[0].withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.arrow_forward_ios,
                    size: 16,
                    color: gradientColors[0],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _launchOnlineCourse(OnlineCourse course) async {
    final currentUser = AuthService().currentUser;
    if (currentUser == null) return;

    await OnlineCourseService.instance.startCourse(course.id, currentUser.id);

    if (!mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => OnlineCourseScreen(contractorId: currentUser.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      body: _isLoading
          ? Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF184492), Color(0xFF2E5A8A)],
                ),
              ),
              child: const Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ),
            )
          : RefreshIndicator(
              onRefresh: _loadData,
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  // Modern Header
                  SliverAppBar(
                    expandedHeight: 140,
                    floating: false,
                    pinned: true,
                    backgroundColor: const Color(0xFF184492),
                    flexibleSpace: FlexibleSpaceBar(
                      background: Container(
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Color(0xFF184492),
                              Color(0xFF2E5A8A),
                              Color(0xFF4A73A8)
                            ],
                          ),
                        ),
                        child: SafeArea(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: Colors.white
                                            .withValues(alpha: 0.15),
                                        borderRadius: BorderRadius.circular(16),
                                        border: Border.all(
                                            color: Colors.white
                                                .withValues(alpha: 0.2),
                                            width: 1),
                                      ),
                                      child: const Icon(Icons.dashboard_rounded,
                                          color: Colors.white, size: 28),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          const Text(
                                            'Contractor Dashboard',
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 24,
                                              fontWeight: FontWeight.bold,
                                              letterSpacing: -0.5,
                                            ),
                                          ),
                                          if (_profile != null)
                                            Text(
                                              'Welcome back, ${_profile!.name}',
                                              style: TextStyle(
                                                color: Colors.white
                                                    .withValues(alpha: 0.8),
                                                fontSize: 14,
                                                fontWeight: FontWeight.w400,
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                    Container(
                                      margin: const EdgeInsets.only(right: 8),
                                      decoration: BoxDecoration(
                                        color:
                                            Colors.white.withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: IconButton(
                                        icon: const Icon(Icons.refresh_rounded,
                                            color: Colors.white, size: 22),
                                        onPressed: _loadData,
                                      ),
                                    ),
                                    Container(
                                      margin: const EdgeInsets.only(right: 16),
                                      decoration: BoxDecoration(
                                        color:
                                            Colors.white.withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: IconButton(
                                        icon: const Icon(Icons.logout_rounded,
                                            color: Colors.white, size: 22),
                                        onPressed: _logout,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    actions: [],
                  ),
                  // Main Content with Card Layout
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Top Row: Application Status and Current Certificates
              // Main content row
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Left column - Application Status
                  Expanded(
                    flex: 1,
                    child: _buildModernApplicationStatusCard(),
                  ),
                  SizedBox(width: 24),
                  // Right column - Current Certificates
                  Expanded(
                    flex: 1,
                    child: _buildCurrentCertificatesCard(),
                  ),
                ],
              ),
              SizedBox(height: 24),
              // Action cards row
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _buildRegisterNewCertificateCard(),
                  ),
                  SizedBox(width: 24),
                  Expanded(
                    child: _buildBrowseTrainingCard(),
                  ),
                ],
              ),
              SizedBox(height: 24),
              // Action buttons section
              if (_profile != null) _buildActionButtons(),
              SizedBox(height: 24),
              // Notifications section
              _buildNotificationsCard(),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
