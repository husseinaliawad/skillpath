import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:skillpath/models/user.dart';
import 'package:skillpath/models/test.dart';
import 'package:skillpath/services/auth_service.dart';
import 'package:skillpath/services/application_service.dart';
import 'package:skillpath/services/test_service.dart';
import 'package:skillpath/services/question_bank_service.dart';

import 'package:skillpath/screens/login_screen.dart';
import 'package:skillpath/screens/application_detail_screen.dart';

class TrainerDashboard extends StatefulWidget {
  const TrainerDashboard({super.key});

  @override
  State<TrainerDashboard> createState() => _TrainerDashboardState();
}

class _TrainerDashboardState extends State<TrainerDashboard> {
  List<ContractorProfile> _applications = [];
  ApplicationStatus? _selectedFilter;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadApplications();
  }

  Future<void> _loadApplications() async {
    setState(() => _isLoading = true);
    
    final applications = await ApplicationService().getAllApplications();
    setState(() {
      _applications = applications;
      _isLoading = false;
    });
  }

  Future<void> _logout() async {
    await AuthService().logout();
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
    );
  }

  List<ContractorProfile> get _filteredApplications {
    if (_selectedFilter == null) return _applications;
    return _applications.where((app) => app.status == _selectedFilter).toList();
  }

  String _getStatusText(ApplicationStatus status) {
    switch (status) {
      case ApplicationStatus.submitted:
        return 'Submitted';
      case ApplicationStatus.rejected:
        return 'Rejected';
      case ApplicationStatus.approved:
        return 'Approved';
      case ApplicationStatus.pendingPayment:
        return 'Pending Payment';
      case ApplicationStatus.pendingTrainerVerification:
        return 'Payment Verification';
      case ApplicationStatus.readyForTest:
        return 'Ready for Test';

      case ApplicationStatus.testCompleted:
        return 'Test Completed';
      case ApplicationStatus.testAssigned:
        return 'Test Assigned'; // Legacy status - should not appear after migration
      case ApplicationStatus.passed:
        return 'Passed';
      case ApplicationStatus.failed:
        return 'Failed';
      case ApplicationStatus.failedEligibleForRebook:
        return 'Failed – Eligible for Rebook';
    }
  }

  Color _getStatusColor(ApplicationStatus status) {
    // All status buttons use the same color #184492 as requested
    return const Color(0xFF184492);
  }

  Future<void> _confirmPayment(ContractorProfile application) async {
    try {
      await ApplicationService().updateApplicationStatus(
        applicationId: application.id,
        status: ApplicationStatus.readyForTest,
      );
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Payment confirmed for ${application.name}. They can now take the test.'),
          backgroundColor: const Color(0xFF28A745),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      );
      
      _loadApplications(); // Refresh the list
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error confirming payment: $e'),
          backgroundColor: const Color(0xFFDC3545),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      );
    }
  }

  Future<void> _showCreateSessionDialog() async {
    DateTime selectedDate = DateTime.now();
    TimeOfDay selectedTime = TimeOfDay.now();
    final maxAttendeesController = TextEditingController(text: '10');
    TestTemplate? selectedTemplate;
    
    // Ensure service is initialized and load available test templates
    final questionBank = QuestionBankService();
    await questionBank.initialize(); // Force initialization
    final allTemplates = questionBank.testTemplates;
    final availableTemplates = allTemplates.where((t) => t.isActive).toList();
    
    await showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Dialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Container(
                  width: 480,
                  padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title
                    const Text(
                      'Create Test Session',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 20),
                    
                    // Date field
                    InkWell(
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: selectedDate,
                          firstDate: DateTime.now(),
                          lastDate: DateTime.now().add(const Duration(days: 365)),
                        );
                        if (picked != null) {
                          setState(() => selectedDate = picked);
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.withValues(alpha: 0.3)),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.calendar_today, size: 20, color: Colors.grey),
                            const SizedBox(width: 12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Date', style: TextStyle(fontSize: 12, color: Colors.grey)),
                                Text('${selectedDate.day}/${selectedDate.month}/${selectedDate.year}', 
                                     style: const TextStyle(fontSize: 14)),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    
                    // Time field
                    InkWell(
                      onTap: () async {
                        final picked = await showTimePicker(
                          context: context,
                          initialTime: selectedTime,
                        );
                        if (picked != null) {
                          setState(() => selectedTime = picked);
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.withValues(alpha: 0.3)),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.access_time, size: 20, color: Colors.grey),
                            const SizedBox(width: 12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Time', style: TextStyle(fontSize: 12, color: Colors.grey)),
                                Text(selectedTime.format(context), style: const TextStyle(fontSize: 14)),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    // Maximum attendees field
                    SizedBox(
                      width: double.infinity,
                      child: TextField(
                        controller: maxAttendeesController,
                        decoration: InputDecoration(
                          labelText: 'Maximum Attendees',
                          prefixIcon: const Icon(Icons.people, size: 20),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                          isDense: true,
                        ),
                        keyboardType: TextInputType.number,
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    // Test Template Dropdown
                    DropdownButtonFormField<TestTemplate>(
                      decoration: InputDecoration(
                        labelText: 'Exam Template *',
                        prefixIcon: const Icon(Icons.quiz, size: 20),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                        hintText: 'Select a test template',
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                        isDense: true,
                      ),
                      value: selectedTemplate,
                      isExpanded: true,
                      items: availableTemplates.map((template) {
                        return DropdownMenuItem<TestTemplate>(
                          value: template,
                          child: Container(
                            constraints: const BoxConstraints(maxHeight: 60),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  template.name,
                                  style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 2),
                                if (template.description.isNotEmpty)
                                  Text(
                                    template.description,
                                    style: const TextStyle(fontSize: 11, color: Colors.grey),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                Text(
                                  '${template.questionIds.length} questions • ${template.duration}min • ${template.passingScore}% pass',
                                  style: const TextStyle(fontSize: 11, color: Colors.grey),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                      onChanged: (template) {
                        setState(() => selectedTemplate = template);
                      },
                    ),
                    const SizedBox(height: 24),
                    
                    // Action buttons
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Cancel'),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: selectedTemplate == null ? null : () async {
                            try {
                              final maxAttendees = int.parse(maxAttendeesController.text);
                              final dateTime = DateTime(
                                selectedDate.year,
                                selectedDate.month,
                                selectedDate.day,
                                selectedTime.hour,
                                selectedTime.minute,
                              );
                              
                              final trainerId = AuthService().currentUser?.id ?? '';
                              
                              await TestService().createTestSession(
                                dateTime: dateTime,
                                maxAttendees: maxAttendees,
                                trainerId: trainerId,
                                testTemplateId: selectedTemplate!.id,
                              );
                              
                              if (!mounted) return;
                              Navigator.pop(context);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Test session created successfully using "${selectedTemplate!.name}" template!'),
                                  backgroundColor: const Color(0xFF28A745),
                                  behavior: SnackBarBehavior.floating,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                ),
                              );
                            } catch (e) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Error creating session: $e'),
                                  backgroundColor: const Color(0xFFDC3545),
                                  behavior: SnackBarBehavior.floating,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                ),
                              );
                            }
                          },
                          child: const Text('Create Session'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              ),
            );
          },
        );
      },
    );
  }





  Widget _buildSidebarNavigationItem({
    required String label,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: Container(
          margin: const EdgeInsets.only(bottom: 2),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                size: 18,
                color: Colors.grey[600],
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey[700],
                  ),
                ),
              ),
              Icon(
                Icons.chevron_right,
                size: 16,
                color: Colors.grey[400],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSidebarFilterOption({
    required String label,
    required int count,
    required bool isSelected,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: Container(
          margin: const EdgeInsets.only(bottom: 2),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? color.withValues(alpha: 0.08) : Colors.transparent,
            borderRadius: BorderRadius.circular(6),
            border: isSelected 
                ? Border.all(color: color.withValues(alpha: 0.2), width: 1)
                : null,
          ),
          child: Row(
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: color,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                    color: isSelected ? color : Colors.grey[700],
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: isSelected ? color.withValues(alpha: 0.15) : Colors.grey[200],
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '$count',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: isSelected ? color : Colors.grey[600],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDesktopApplicationCard(ContractorProfile application) {
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: Colors.grey[200]!),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            offset: const Offset(0, 1),
            blurRadius: 2,
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(6),
        child: InkWell(
          borderRadius: BorderRadius.circular(6),
          onTap: () async {
            final result = await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ApplicationDetailScreen(
                  application: application,
                ),
              ),
            );
            if (result == true) {
              _loadApplications();
            }
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                // Compact Avatar
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        const Color(0xFF184492),
                        const Color(0xFF184492).withValues(alpha: 0.8),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Center(
                    child: Text(
                      application.name.isNotEmpty ? application.name[0].toUpperCase() : 'U',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),

                // Name & ID (more compact)
                Expanded(
                  flex: 3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        application.name,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1A1A1A),
                        ),
                      ),
                      Text(
                        'ID: ${application.idNumber}',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey[600],
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),

                // Email (more compact)
                Expanded(
                  flex: 3,
                  child: Text(
                    application.email,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF1A1A1A),
                      fontWeight: FontWeight.w400,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),

                // Phone (compact)
                Expanded(
                  flex: 2,
                  child: Text(
                    application.phone,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF1A1A1A),
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ),

                // Date (compact)
                SizedBox(
                  width: 60,
                  child: Text(
                    '${application.createdAt.day}/${application.createdAt.month}/${application.createdAt.year}',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ),

                const SizedBox(width: 8),

                // Status (more compact) - with fixed width aligned to match header
                SizedBox(
                  width: 85,
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: _getStatusColor(application.status),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        _getStatusText(application.status),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ),

                const SizedBox(width: 8),

                // Actions removed (three-dot menu not needed since row tap opens details)
                const SizedBox(width: 0),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredApps = _filteredApplications;
    final isDesktop = MediaQuery.of(context).size.width > 800;

    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Color(0xFFF8F9FA),
        body: Center(
          child: CircularProgressIndicator(
            color: Color(0xFF184492),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: isDesktop ? _buildDesktopLayout() : _buildMobileLayout(),
      floatingActionButton: isDesktop ? null : Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF184492), Color(0xFF2B5CB8)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF184492).withValues(alpha: 0.3),
              offset: const Offset(0, 4),
              blurRadius: 12,
              spreadRadius: 0,
            ),
          ],
        ),
        child: FloatingActionButton.extended(
          onPressed: _showCreateSessionDialog,
          backgroundColor: Colors.transparent,
          elevation: 0,
          icon: const Icon(Icons.add_circle, color: Colors.white, size: 24),
          label: const Text(
            'Create Test Session',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDesktopLayout() {
    final filteredApps = _filteredApplications;
    
    return Column(
      children: [
        // Compact top bar
        Container(
          height: 64,
          decoration: const BoxDecoration(
            color: Color(0xFF184492),
            boxShadow: [
              BoxShadow(
                color: Color.fromRGBO(24, 68, 146, 0.15),
                offset: Offset(0, 2),
                blurRadius: 8,
                spreadRadius: 0,
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            child: Row(
              children: [
                // Left side - Title
                const Text(
                  'Trainer Dashboard',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    letterSpacing: -0.3,
                  ),
                ),
                
                const Spacer(),
                
                // Right side - Action buttons (more compact)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Create Test Session button
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: TextButton.icon(
                        onPressed: _showCreateSessionDialog,
                        icon: const Icon(
                          Icons.add_circle,
                          color: Color(0xFF184492),
                          size: 18,
                        ),
                        label: const Text(
                          'Create Test Session',
                          style: TextStyle(
                            color: Color(0xFF184492),
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          backgroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(width: 8),

                    // Refresh button
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.2),
                          width: 1,
                        ),
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.refresh, color: Colors.white, size: 18),
                        onPressed: _loadApplications,
                        tooltip: 'Refresh Applications',
                        padding: const EdgeInsets.all(8),
                        constraints: const BoxConstraints(),
                      ),
                    ),

                    const SizedBox(width: 8),

                    // Logout button
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.2),
                          width: 1,
                        ),
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.logout, color: Colors.white, size: 18),
                        onPressed: _logout,
                        tooltip: 'Logout',
                        padding: const EdgeInsets.all(8),
                        constraints: const BoxConstraints(),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),

        // Content area with sidebar and main content
        Expanded(
          child: Row(
            children: [
              // Compact sidebar
              Container(
                width: 240,
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border(
                    right: BorderSide(color: Colors.grey[200]!, width: 1),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Filters section
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Filters',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1A1A1A),
                              ),
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              'By Status',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF666666),
                              ),
                            ),
                            const SizedBox(height: 8),
                            
                            // Status filters (more compact)
                            _buildSidebarFilterOption(
                              label: 'All',
                              count: _applications.length,
                              isSelected: _selectedFilter == null,
                              color: const Color(0xFF666666),
                              onTap: () {
                                setState(() {
                                  _selectedFilter = null;
                                });
                              },
                            ),
                            
                            _buildSidebarFilterOption(
                              label: 'Submitted',
                              count: _applications.where((app) => app.status == ApplicationStatus.submitted).length,
                              isSelected: _selectedFilter == ApplicationStatus.submitted,
                              color: _getStatusColor(ApplicationStatus.submitted),
                              onTap: () {
                                setState(() {
                                  _selectedFilter = _selectedFilter == ApplicationStatus.submitted 
                                      ? null : ApplicationStatus.submitted;
                                });
                              },
                            ),
                            
                            _buildSidebarFilterOption(
                              label: 'Rejected',
                              count: _applications.where((app) => app.status == ApplicationStatus.rejected).length,
                              isSelected: _selectedFilter == ApplicationStatus.rejected,
                              color: _getStatusColor(ApplicationStatus.rejected),
                              onTap: () {
                                setState(() {
                                  _selectedFilter = _selectedFilter == ApplicationStatus.rejected 
                                      ? null : ApplicationStatus.rejected;
                                });
                              },
                            ),

                            _buildSidebarFilterOption(
                              label: 'Approved',
                              count: _applications.where((app) => app.status == ApplicationStatus.approved).length,
                              isSelected: _selectedFilter == ApplicationStatus.approved,
                              color: _getStatusColor(ApplicationStatus.approved),
                              onTap: () {
                                setState(() {
                                  _selectedFilter = _selectedFilter == ApplicationStatus.approved 
                                      ? null : ApplicationStatus.approved;
                                });
                              },
                            ),

                            _buildSidebarFilterOption(
                              label: 'Ready for Test',
                              count: _applications.where((app) => app.status == ApplicationStatus.readyForTest).length,
                              isSelected: _selectedFilter == ApplicationStatus.readyForTest,
                              color: _getStatusColor(ApplicationStatus.readyForTest),
                              onTap: () {
                                setState(() {
                                  _selectedFilter = _selectedFilter == ApplicationStatus.readyForTest 
                                      ? null : ApplicationStatus.readyForTest;
                                });
                              },
                            ),

                            const SizedBox(height: 12),
                            
                            // Add Filter button (compact)
                            InkWell(
                              onTap: () {},
                              borderRadius: BorderRadius.circular(4),
                              child: Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
                                child: Row(
                                  children: [
                                    const Icon(Icons.add, size: 14, color: Color(0xFF184492)),
                                    const SizedBox(width: 6),
                                    const Text(
                                      'Add Filter',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF184492),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),

                            const SizedBox(height: 16),
                            
                            // SCORM Section Divider
                            const Divider(thickness: 1, color: Color(0xFFE0E0E0)),
                            const SizedBox(height: 12),
                            
                            const Text(
                              'Training Content',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF666666),
                              ),
                            ),
                            const SizedBox(height: 8),
                            
                            // Online Training - Default course available
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.green.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(color: Colors.green.withValues(alpha: 0.3)),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.check_circle, size: 16, color: Colors.green),
                                  const SizedBox(width: 8),
                                  const Text(
                                    'Solar Safety Course Ready',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.green,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            
                            const SizedBox(height: 12),
                            
                            // New navigation items
                            _buildSidebarNavigationItem(
                              label: 'Exams',
                              icon: Icons.quiz_outlined,
                              onTap: () {
                                // TODO: Navigate to Exams section
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Exams section coming soon')),
                                );
                              },
                            ),
                            
                            const SizedBox(height: 4),
                            
                            _buildSidebarNavigationItem(
                              label: 'Question Bank',
                              icon: Icons.help_outline,
                              onTap: () {
                                // TODO: Navigate to Question Bank section
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Question Bank section coming soon')),
                                );
                              },
                            ),
                            
                            const SizedBox(height: 4),
                            
                            _buildSidebarNavigationItem(
                              label: 'Grading',
                              icon: Icons.grade_outlined,
                              onTap: () {
                                // TODO: Navigate to Grading section
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Grading section coming soon')),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Main content (more compact)
              Expanded(
                child: Container(
                  color: const Color(0xFFF8F9FA),
                  child: filteredApps.isEmpty
                      ? const Center(
                          child: Text(
                            'No applications found',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.grey,
                            ),
                          ),
                        )
                      : Column(
                          children: [
                            // Header row - EXACT alignment with data rows
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                border: Border(
                                  bottom: BorderSide(color: Colors.grey[200]!, width: 1),
                                ),
                              ),
                              child: Row(
                                children: [
                                  // Avatar space - EXACT match with data row
                                  const SizedBox(width: 28), // Avatar width
                                  const SizedBox(width: 10), // Avatar spacing
                                  
                                  // Applicant column - EXACT match with data row flex:3
                                  Expanded(
                                    flex: 3,
                                    child: Text(
                                      'APPLICANT',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.grey[600],
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                  ),

                                  // Email column - EXACT match with data row flex:3  
                                  Expanded(
                                    flex: 3,
                                    child: Text(
                                      'EMAIL',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.grey[600],
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                  ),

                                  // Phone column - EXACT match with data row flex:2
                                  Expanded(
                                    flex: 2,
                                    child: Text(
                                      'PHONE',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.grey[600],
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                  ),

                                  // Date column - EXACT match with data row width
                                  SizedBox(
                                    width: 60,
                                    child: Text(
                                      'DATE',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.grey[600],
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                  ),
                                  
                                  const SizedBox(width: 8), // EXACT match with data row spacing

                                  // Status column - EXACT match with data row width
                                  SizedBox(
                                    width: 85,
                                    child: Text(
                                      'STATUS',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.grey[600],
                                        letterSpacing: 0.5,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ),

                                  const SizedBox(width: 8), // EXACT match with data row spacing
                                  
                                  // Action column space - match with removed actions column
                                  const SizedBox(width: 0), // No action column since three-dots were removed
                                ],
                              ),
                            ),
                            // Application list
                            Expanded(
                              child: ListView.builder(
                                padding: const EdgeInsets.all(12),
                                itemCount: filteredApps.length,
                                itemBuilder: (context, index) {
                                  return _buildDesktopApplicationCard(filteredApps[index]);
                                },
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMobileLayout() {
    // Keep the existing mobile layout for smaller screens
    final filteredApps = _filteredApplications;

    return RefreshIndicator(
      onRefresh: _loadApplications,
      color: const Color(0xFF184492),
      child: CustomScrollView(
        slivers: [
          // Mobile App Bar
          SliverAppBar(
            expandedHeight: 120,
            floating: false,
            pinned: true,
            elevation: 0,
            backgroundColor: const Color(0xFF184492),
            flexibleSpace: FlexibleSpaceBar(
              title: const Text(
                'Trainer Dashboard',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
              ),
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(0xFF184492),
                      Color(0xFF2B5CB8),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
              ),
            ),
          ),

          // Mobile content continues here...
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Mobile layout - filter chips and applications would go here',
                style: TextStyle(color: Colors.grey[600]),
              ),
            ),
          ),
        ],
      ),
    );
  }
}