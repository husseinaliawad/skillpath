import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:skillpath/models/user.dart';
import 'package:skillpath/models/test.dart';
import 'package:skillpath/services/application_service.dart';
import 'package:skillpath/services/test_service.dart';
import 'package:skillpath/utils/download_helper.dart';
import 'package:skillpath/utils/file_io_helper.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApplicationDetailScreen extends StatefulWidget {
  final ContractorProfile application;

  const ApplicationDetailScreen({
    super.key,
    required this.application,
  });

  @override
  State<ApplicationDetailScreen> createState() => _ApplicationDetailScreenState();
}

class _ApplicationDetailScreenState extends State<ApplicationDetailScreen> {
  final _commentController = TextEditingController();
  final _sadadController = TextEditingController();
  bool _isLoading = false;
  late ContractorProfile _application;

  @override
  void initState() {
    super.initState();
    _application = widget.application;
    _commentController.text = _application.rejectionComment ?? '';
    _sadadController.text = _application.sadadNumber ?? '';
  }

  @override
  void dispose() {
    _commentController.dispose();
    _sadadController.dispose();
    super.dispose();
  }

  Future<void> _updateStatus(ApplicationStatus newStatus, {String? comment, String? sadadNumber}) async {
    setState(() => _isLoading = true);

    try {
      await ApplicationService().updateApplicationStatus(
        applicationId: _application.id,
        status: newStatus,
        comment: comment,
        sadadNumber: sadadNumber,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Status updated to ${_getStatusText(newStatus)}'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context, true); // Return true to indicate changes were made
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to update status: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _assignTest() async {
    setState(() => _isLoading = true);

    try {
      await ApplicationService().updateApplicationStatus(
        applicationId: _application.id,
        status: ApplicationStatus.testAssigned,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Test has been assigned to the contractor'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to assign test: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _downloadDocument(String filePath) async {
    try {
      // Get the file data from storage based on the file path/key
      final Uint8List? fileBytes = await _getFileBytes(filePath);
      
      if (fileBytes == null) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('File not found'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      final fileName = filePath.split('/').last;
      
      await downloadFile(fileBytes, fileName);
      
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Downloaded: $fileName'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to download file: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<Uint8List?> _getFileBytes(String filePath) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final fileKey = 'file_data_${filePath.replaceAll('/', '_').replaceAll('\\', '_')}';
      final base64String = prefs.getString(fileKey);
      
      if (base64String != null) {
        return base64Decode(base64String);
      }
      
      // For non-web platforms, try to read from actual file path if base64 not found
      if (!kIsWeb) {
        try {
          // Use conditional import for File - only available on non-web
          final fileData = await _readFileFromPath(filePath);
          return fileData;
        } catch (_) {
          return null;
        }
      }
      
      return null;
    } catch (e) {
      debugPrint('Error getting file bytes: $e');
      return null;
    }
  }

  Future<Uint8List?> _readFileFromPath(String filePath) async {
    if (kIsWeb) return null;
    
    try {
      return await readFileIO(filePath);
    } catch (e) {
      debugPrint('Error reading file from path: $e');
    }
    return null;
  }

  void _showRejectDialog() {
    // Reset the controller for fresh input
    _commentController.clear();
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Container(
            width: 400,
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header
                Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF79037).withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.warning_amber,
                        color: Color(0xFFF79037),
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 16),
                    const Expanded(
                      child: Text(
                        'Reject Application',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFF79037),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                // Content
                const Text(
                  'Please provide a detailed reason for rejecting this application. This will be visible to the contractor.',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.black54,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 20),
                // Text Field
                TextField(
                  controller: _commentController,
                  maxLines: 4,
                  decoration: InputDecoration(
                    hintText: 'Enter rejection reason... (Required)',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey.withValues(alpha: 0.3)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFFF79037), width: 2),
                    ),
                    filled: true,
                    fillColor: Colors.grey.withValues(alpha: 0.05),
                  ),
                  onChanged: (value) {
                    setDialogState(() {}); // Trigger dialog rebuild to enable/disable button
                  },
                ),
                const SizedBox(height: 24),
                // Actions
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () => Navigator.pop(context),
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: const Text(
                          'Cancel',
                          style: TextStyle(
                            color: Colors.grey,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _commentController.text.trim().isEmpty ? null : () {
                          Navigator.pop(context);
                          _updateStatus(ApplicationStatus.rejected, comment: _commentController.text.trim());
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFF79037),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          elevation: 0,
                        ),
                        child: const Text(
                          'Reject',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showSadadDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Container(
            width: 400,
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header
                Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: const Color(0xFF28A745).withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.check_circle,
                        color: Color(0xFF28A745),
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 16),
                    const Expanded(
                      child: Text(
                        'Approve Application',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF28A745),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                // Content
                const Text(
                  'Please enter the SADAD payment number for this approved application. The contractor will receive this number for payment.',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.black54,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 20),
                // Text Field
                TextField(
                  controller: _sadadController,
                  decoration: InputDecoration(
                    hintText: 'Enter SADAD Number... (Required)',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey.withValues(alpha: 0.3)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFF28A745), width: 2),
                    ),
                    filled: true,
                    fillColor: Colors.grey.withValues(alpha: 0.05),
                    prefixIcon: const Icon(Icons.payment, color: Color(0xFF28A745)),
                  ),
                  keyboardType: TextInputType.number,
                  onChanged: (value) {
                    setDialogState(() {}); // Trigger dialog rebuild to enable/disable button
                  },
                ),
                const SizedBox(height: 24),
                // Actions
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () => Navigator.pop(context),
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: const Text(
                          'Cancel',
                          style: TextStyle(
                            color: Colors.grey,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _sadadController.text.trim().isEmpty ? null : () {
                          Navigator.pop(context);
                          _updateStatus(
                            ApplicationStatus.pendingPayment, 
                            sadadNumber: _sadadController.text.trim(),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF28A745),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          elevation: 0,
                        ),
                        child: const Text(
                          'Approve & Send',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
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
      case ApplicationStatus.passed:
        return 'Passed';
      case ApplicationStatus.failed:
        return 'Failed';
      case ApplicationStatus.failedEligibleForRebook:
        return 'Failed – Eligible to Rebook';
      case ApplicationStatus.testAssigned:
        return 'Ready for Test'; // Legacy status - migrated to readyForTest
    }
  }

  Color _getStatusColor(ApplicationStatus status) {
    switch (status) {
      case ApplicationStatus.submitted:
        return const Color(0xFF184492);
      case ApplicationStatus.rejected:
      case ApplicationStatus.failed:
        return const Color(0xFFDC3545);
      case ApplicationStatus.failedEligibleForRebook:
        return const Color(0xFFF79037);
      case ApplicationStatus.approved:
      case ApplicationStatus.passed:
        return const Color(0xFF28A745);
      case ApplicationStatus.pendingPayment:
      case ApplicationStatus.pendingTrainerVerification:
      case ApplicationStatus.readyForTest:

      case ApplicationStatus.testCompleted:
        return const Color(0xFF6F42C1);
      case ApplicationStatus.testAssigned:
        return Colors.orange; // Legacy status - migrated to readyForTest
    }
  }

  IconData _getStatusIcon(ApplicationStatus status) {
    switch (status) {
      case ApplicationStatus.submitted:
        return Icons.schedule;
      case ApplicationStatus.rejected:
      case ApplicationStatus.failed:
        return Icons.close;
      case ApplicationStatus.failedEligibleForRebook:
        return Icons.refresh;
      case ApplicationStatus.approved:
      case ApplicationStatus.passed:
        return Icons.check;
      case ApplicationStatus.pendingPayment:
        return Icons.payment;
      case ApplicationStatus.pendingTrainerVerification:
        return Icons.verified;
      case ApplicationStatus.readyForTest:
        return Icons.quiz;
      case ApplicationStatus.testAssigned:
        return Icons.quiz; // Legacy status - same as readyForTest
      case ApplicationStatus.testCompleted:
        return Icons.done_all;
    }
  }

  Widget _buildActionButtons() {
    final status = _application.status;
    
    List<Widget> buttons = [];

    switch (status) {
      case ApplicationStatus.submitted:
        // Approve or Reject
        buttons.addAll([
          Container(
            height: 40,
            child: ElevatedButton.icon(
              onPressed: _isLoading ? null : _showSadadDialog,
              icon: const Icon(Icons.check_circle, color: Colors.white, size: 16),
              label: const Text('Approve', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 14)),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF28A745),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                padding: const EdgeInsets.symmetric(horizontal: 16),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            height: 40,
            child: OutlinedButton.icon(
              onPressed: _isLoading ? null : _showRejectDialog,
              icon: const Icon(Icons.cancel, color: Color(0xFFF79037), size: 16),
              label: const Text('Reject', style: TextStyle(color: Color(0xFFF79037), fontWeight: FontWeight.w600, fontSize: 14)),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFFF79037),
                side: const BorderSide(color: Color(0xFFF79037), width: 1.5),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                padding: const EdgeInsets.symmetric(horizontal: 16),
              ),
            ),
          ),
        ]);
        break;
      
      case ApplicationStatus.pendingPayment:
        // No action - waiting for contractor to confirm payment
        break;
      
      case ApplicationStatus.pendingTrainerVerification:
        // Trainer verifies payment and assigns test
        buttons.add(
          Container(
            height: 40,
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _isLoading ? null : () => _updateStatus(ApplicationStatus.readyForTest),
              icon: const Icon(Icons.verified_user, color: Colors.white, size: 16),
              label: const Text('Verify Payment & Enable Test Booking', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 14)),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF184492),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                padding: const EdgeInsets.symmetric(horizontal: 16),
              ),
            ),
          ),
        );
        break;
      
      case ApplicationStatus.testCompleted:
        // Automatically process based on test results
        buttons.add(
          FutureBuilder(
            future: TestService().getTestResult(_application.id),
            builder: (context, snapshot) {
              if (snapshot.hasData) {
                final result = snapshot.data!;
                final passed = result.passed;
                return Container(
                  height: 40,
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _isLoading ? null : () => _updateStatus(
                      passed ? ApplicationStatus.passed : ApplicationStatus.failed,
                    ),
                    icon: Icon(passed ? Icons.check_circle : Icons.cancel, color: Colors.white, size: 16),
                    label: Text(
                      passed ? 'Finalize as Passed' : 'Finalize as Failed',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 14),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: passed ? const Color(0xFF28A745) : const Color(0xFFDC3545),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                    ),
                  ),
                );
              }
              return const Center(child: CircularProgressIndicator(color: Color(0xFF184492)));
            },
          ),
        );
        break;
      
      case ApplicationStatus.testAssigned:
        // Legacy status - no actions needed, will be migrated to readyForTest
        break;
      
      default:
        // No manual actions for other statuses - system controlled
        break;
    }

    if (buttons.isEmpty) {
      return Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withValues(alpha: 0.1),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.grey.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.info_outline,
                  color: Colors.grey[600],
                  size: 24,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'No Actions Available',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[800],
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'This status is system-controlled and doesn\'t require manual intervention.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: const Color(0xFF184492).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.touch_app,
                    color: Color(0xFF184492),
                    size: 16,
                  ),
                ),
                const SizedBox(width: 10),
                const Text(
                  'Available Actions',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF184492),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            if (_isLoading)
              const Center(
                child: CircularProgressIndicator(color: Color(0xFF184492)),
              )
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: buttons,
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text(
          _application.name,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            color: Colors.white,
            fontSize: 18,
          ),
        ),
        backgroundColor: const Color(0xFF184492),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        toolbarHeight: 64,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Compact Header Card
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF184492), Color(0xFF2154A3)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF184492).withValues(alpha: 0.2),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    // Profile Avatar with Status
                    Stack(
                      alignment: Alignment.bottomRight,
                      children: [
                        Container(
                          width: 64,
                          height: 64,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.3),
                              width: 2,
                            ),
                          ),
                          child: Center(
                            child: Text(
                              _application.name.isNotEmpty ? _application.name[0].toUpperCase() : 'U',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        Container(
                          width: 20,
                          height: 20,
                          decoration: BoxDecoration(
                            color: _getStatusColor(_application.status),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                          child: Icon(
                            _getStatusIcon(_application.status),
                            size: 10,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 16),
                    // Name and ID
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _application.name,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'ID: ${_application.idNumber}',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.8),
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Status Chip
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _getStatusIcon(_application.status),
                            size: 14,
                            color: Colors.white,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            _getStatusText(_application.status),
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Compact Personal Information
            _buildCompactInfoCard(
              'Personal Information',
              Icons.person,
              [
                _buildCompactInfoRow('Email', _application.email, Icons.email),
                _buildCompactInfoRow('Phone', _application.phone, Icons.phone),
                _buildCompactInfoRow('Certification', _application.certificationType.displayName, Icons.verified),
                _buildCompactInfoRow('Applied', 
                    '${_application.createdAt.day}/${_application.createdAt.month}/${_application.createdAt.year}', Icons.calendar_today),
                if (_application.updatedAt != null)
                  _buildCompactInfoRow('Last Updated', 
                      '${_application.updatedAt!.day}/${_application.updatedAt!.month}/${_application.updatedAt!.year}', Icons.update),
              ],
            ),
            const SizedBox(height: 12),

            // Compact SADAD Number (if available)
            if (_application.sadadNumber != null) ...[
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF28A745), Color(0xFF34CE57)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF28A745).withValues(alpha: 0.2),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.account_balance_wallet,
                        color: Colors.white,
                        size: 20,
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'SADAD Number',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.9),
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _application.sadadNumber!,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'monospace',
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],

            // Compact Documents
            if (_application.documentPaths.isNotEmpty) ...[
              _buildCompactInfoCard(
                'Documents (${_application.documentPaths.length})',
                Icons.folder_open,
                [
                  ...List.generate(_application.documentPaths.length, (index) {
                    final path = _application.documentPaths[index];
                    final fileName = path.split('/').last;
                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.grey.withValues(alpha: 0.05),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: Colors.grey.withValues(alpha: 0.2),
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: const Color(0xFFDC3545).withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(
                              Icons.picture_as_pdf,
                              color: Color(0xFFDC3545),
                              size: 18,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  fileName,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                    color: Colors.black87,
                                  ),
                                ),
                                Text(
                                  'PDF Document',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Colors.grey[600],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: const Color(0xFF184492).withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: IconButton(
                              onPressed: () => _downloadDocument(path),
                              icon: const Icon(
                                Icons.download,
                                color: Color(0xFF184492),
                                size: 16,
                              ),
                              tooltip: 'Download file',
                              padding: EdgeInsets.zero,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
              const SizedBox(height: 12),
            ],

            // Compact Profile Photo
            if (_application.profilePhotoPath != null) ...[
              _buildCompactInfoCard(
                'Profile Photo',
                Icons.person,
                [
                  Center(
                    child: Stack(
                      children: [
                        Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.grey.withValues(alpha: 0.2),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: FutureBuilder<Uint8List?>(
                              future: _getFileBytes(_application.profilePhotoPath!),
                              builder: (context, snapshot) {
                                if (snapshot.hasData && snapshot.data != null) {
                                  return Image.memory(
                                    snapshot.data!,
                                    fit: BoxFit.cover,
                                  );
                                } else {
                                  return Container(
                                    color: Colors.grey.withValues(alpha: 0.1),
                                    child: const Center(
                                      child: Column(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Icon(Icons.image_not_supported, size: 24, color: Colors.grey),
                                          SizedBox(height: 4),
                                          Text('Failed to load', style: TextStyle(color: Colors.grey, fontSize: 10)),
                                        ],
                                      ),
                                    ),
                                  );
                                }
                              },
                            ),
                          ),
                        ),
                        Positioned(
                          top: 4,
                          right: 4,
                          child: Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              color: const Color(0xFF184492),
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.2),
                                  blurRadius: 4,
                                  offset: const Offset(0, 1),
                                ),
                              ],
                            ),
                            child: IconButton(
                              onPressed: () => _downloadDocument(_application.profilePhotoPath!),
                              icon: const Icon(Icons.download, color: Colors.white, size: 12),
                              tooltip: 'Download profile photo',
                              padding: EdgeInsets.zero,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
            ],

            // Compact Rejection Comment
            if (_application.rejectionComment != null) ...[
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFF79037).withValues(alpha: 0.3)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withValues(alpha: 0.1),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: const Color(0xFFF79037).withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(
                              Icons.warning_amber,
                              color: Color(0xFFF79037),
                              size: 16,
                            ),
                          ),
                          const SizedBox(width: 10),
                          const Text(
                            'Rejection Reason',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFF79037),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF79037).withValues(alpha: 0.05),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: const Color(0xFFF79037).withValues(alpha: 0.2),
                          ),
                        ),
                        child: Text(
                          _application.rejectionComment!,
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.black87,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],

            // Test Results History
            if (_application.status == ApplicationStatus.testCompleted ||
                _application.status == ApplicationStatus.passed ||
                _application.status == ApplicationStatus.failed ||
                _application.status == ApplicationStatus.failedEligibleForRebook) ...[
              FutureBuilder<List<TestResult>>(
                future: TestService().getContractorTestResults(_application.id),
                builder: (context, snapshot) {
                  if (snapshot.hasData && snapshot.data!.isNotEmpty) {
                    final results = snapshot.data!;
                    return _buildCompactInfoCard(
                      'Test Results (${results.length} attempt${results.length == 1 ? '' : 's'})',
                      Icons.quiz,
                      [
                        ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: results.length,
                          separatorBuilder: (context, index) => const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final result = results[index];
                            final attemptNumber = results.length - index; // Show newest first
                            return Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: result.passed 
                                    ? const Color(0xFF28A745).withValues(alpha: 0.05)
                                    : const Color(0xFFDC3545).withValues(alpha: 0.05),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: result.passed 
                                      ? const Color(0xFF28A745).withValues(alpha: 0.3)
                                      : const Color(0xFFDC3545).withValues(alpha: 0.3),
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        width: 24,
                                        height: 24,
                                        decoration: BoxDecoration(
                                          color: result.passed ? const Color(0xFF28A745) : const Color(0xFFDC3545),
                                          shape: BoxShape.circle,
                                        ),
                                        child: Icon(
                                          result.passed ? Icons.check : Icons.close,
                                          color: Colors.white,
                                          size: 14,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        'Attempt #$attemptNumber',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                          color: result.passed ? const Color(0xFF28A745) : const Color(0xFFDC3545),
                                        ),
                                      ),
                                      const Spacer(),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: result.passed ? const Color(0xFF28A745) : const Color(0xFFDC3545),
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        child: Text(
                                          result.passed ? 'PASSED' : 'FAILED',
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 10,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _buildCompactInfoRow('Score', '${result.score}/${result.totalQuestions}', Icons.assignment),
                                      ),
                                      Expanded(
                                        child: _buildCompactInfoRow('Percentage', '${result.percentage.toStringAsFixed(1)}%', Icons.percent),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  _buildCompactInfoRow('Completed', 
                                      '${result.completedAt.day}/${result.completedAt.month}/${result.completedAt.year} at '
                                      '${result.completedAt.hour.toString().padLeft(2, '0')}:'
                                      '${result.completedAt.minute.toString().padLeft(2, '0')}', 
                                      Icons.access_time),
                                ],
                              ),
                            );
                          },
                        ),
                      ],
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
              const SizedBox(height: 12),
            ],

            // Action Buttons
            _buildActionButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildCompactInfoCard(String title, IconData icon, List<Widget> children) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: const Color(0xFF184492).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    icon,
                    color: const Color(0xFF184492),
                    size: 16,
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF184492),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildCompactInfoRow(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: Colors.grey.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(
              icon,
              size: 12,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey[600],
                    letterSpacing: 0.3,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(color: Colors.grey),
            ),
          ),
        ],
      ),
    );
  }
}