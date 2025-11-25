import 'package:flutter/material.dart';
import '../models/online_course.dart';
import '../services/online_course_service.dart';
import 'course_quiz_screen.dart';
import '../services/certificate_service.dart';
import '../utils/download_helper.dart';
import 'dart:convert';
import 'dart:async';

class CourseViewerScreen extends StatefulWidget {
  final OnlineCourse course;
  final String? contractorId;

  const CourseViewerScreen({super.key, required this.course, this.contractorId});

  @override
  State<CourseViewerScreen> createState() => _CourseViewerScreenState();
}

class _CourseViewerScreenState extends State<CourseViewerScreen> {
  final OnlineCourseService _courseService = OnlineCourseService.instance;
  late OnlineCourse _course;
  int _currentModuleIndex = 0;
  int _currentSlideIndex = 0;
  bool _isSidebarCollapsed = false;
  CourseProgress? _progress;
  StreamSubscription<OnlineCourse>? _courseUpdateSubscription;

  @override
  void initState() {
    super.initState();
    _course = widget.course;
    _loadProgress();
    _listenToCourseUpdates();
  }

  @override
  void dispose() {
    _courseUpdateSubscription?.cancel();
    super.dispose();
  }

  void _listenToCourseUpdates() {
    _courseUpdateSubscription = _courseService.getCourseUpdates(_course.id).listen((updatedCourse) {
      if (mounted) {
        setState(() {
          _course = updatedCourse;
        });
      }
    });
  }

  void _loadProgress() async {
    final contractorId = widget.contractorId ?? 'current_user';
    final progress = await _courseService.getUserProgress(_course.id, contractorId);
    if (mounted) {
      setState(() {
        _progress = progress;
      });
    }
  }

  void _markModuleComplete() async {
    final currentModule = _course.modules[_currentModuleIndex];
    final contractorId = widget.contractorId ?? 'current_user';
    await _courseService.markModuleComplete(_course.id, currentModule.id, contractorId);
    _loadProgress();
  }

  bool _isModuleCompleted(CourseModule module) {
    return _progress?.completedModules.contains(module.id) ?? false;
  }

  bool _areAllModulesCompleted() {
    if (_progress == null) return false;
    return _course.modules.every((module) => _progress!.completedModules.contains(module.id));
  }

  Future<void> _startQuiz() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CourseQuizScreen(
          course: _course,
          contractorId: widget.contractorId ?? 'current_user',
        ),
      ),
    );

    if (result == true) {
      setState(() {}); // Refresh to show updated quiz results
    }
  }

  Future<void> _viewCertificate() async {
    final contractorId = widget.contractorId ?? 'current_user';
    
    // Check if quiz has been passed
    final quizResults = await _courseService.getQuizResults(_course.id, contractorId);
    
    if (quizResults != null && quizResults['passed'] == true) {
      // Generate and view certificate
      try {
        final certificateBytes = await CertificateService().generateOnlineCourseCertificate(
          contractorName: 'Contractor', // You might want to get the actual name
          contractorIdNumber: contractorId,
          courseTitle: _course.title,
          quizScore: quizResults['percentage'] ?? 80,
          certificateNumber: 'CERT-${DateTime.now().millisecondsSinceEpoch}',
        );
        
        // Download the certificate
        final fileName = 'certificate_${_course.title.replaceAll(' ', '_')}.pdf';
        await downloadFile(certificateBytes, fileName);
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Certificate downloaded successfully!'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to download certificate: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } else {
      // Quiz not passed or not taken
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('You need to pass the quiz first to get your certificate'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    }
  }

  void _returnToCourses() {
    Navigator.of(context).popUntil((route) => route.settings.name == '/courses' || route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      body: Row(
        children: [
          // Left sidebar - Course modules
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            width: _isSidebarCollapsed ? 80 : 320,
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(
                right: BorderSide(color: Color(0xFFE5E7EB), width: 1),
              ),
            ),
            child: Column(
              children: [
                // Sidebar header
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: const BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: Color(0xFFE5E7EB), width: 1),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: const Color(0xFF3B82F6),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.school, color: Colors.white, size: 20),
                      ),
                      if (!_isSidebarCollapsed) ...[
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Text(
                            'Course Modules',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF111827),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),

                // Module list
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemCount: _course.modules.length,
                    itemBuilder: (context, index) {
                      final module = _course.modules[index];
                      final isSelected = index == _currentModuleIndex;
                      final isCompleted = _isModuleCompleted(module);

                      return Container(
                        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(8),
                            onTap: () {
                              setState(() {
                                _currentModuleIndex = index;
                                _currentSlideIndex = 0;
                              });
                            },
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: isSelected ? const Color(0xFFEFF6FF) : null,
                                borderRadius: BorderRadius.circular(8),
                                border: isSelected 
                                  ? Border.all(color: const Color(0xFF3B82F6), width: 1)
                                  : null,
                              ),
                              child: Row(
                                children: [
                                  // Status indicator
                                  Container(
                                    width: 20,
                                    height: 20,
                                    decoration: BoxDecoration(
                                      color: isCompleted ? Colors.green : Colors.grey[300],
                                      shape: BoxShape.circle,
                                    ),
                                    child: isCompleted
                                        ? const Icon(Icons.check, color: Colors.white, size: 14)
                                        : null,
                                  ),

                                  if (!_isSidebarCollapsed) ...[
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            module.title,
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                                              color: const Color(0xFF111827),
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            '${module.estimatedDuration} min',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: Colors.grey[500],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),

                // Collapse button
                Container(
                  padding: const EdgeInsets.all(12),
                  child: IconButton(
                    onPressed: () {
                      setState(() {
                        _isSidebarCollapsed = !_isSidebarCollapsed;
                      });
                    },
                    icon: Icon(
                      _isSidebarCollapsed ? Icons.chevron_right : Icons.chevron_left,
                      color: Colors.grey[600],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Main content area
          Expanded(
            child: Column(
              children: [
                // Header
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    border: Border(
                      bottom: BorderSide(color: Color(0xFFE5E7EB), width: 1),
                    ),
                  ),
                  child: Row(
                    children: [
                      // Course icon
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: const Color(0xFF3B82F6),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Center(
                          child: Text(
                            'SAF',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(width: 16),

                      // Course info
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Safety Training Module',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF111827),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Clear, focused micro-learning: understand hazards and emergency steps.',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Progress indicator
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          const Text(
                            'Progress',
                            style: TextStyle(
                              fontSize: 12,
                              color: Color(0xFF6B7280),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            width: 120,
                            height: 8,
                            decoration: BoxDecoration(
                              color: const Color(0xFFE5E7EB),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: FractionallySizedBox(
                              alignment: Alignment.centerLeft,
                              widthFactor: _progress != null
                                  ? _progress!.completedModules.length / _course.modules.length
                                  : 0.0,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: const Color(0xFF3B82F6),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(width: 16),
                      
                      // Return to courses button
                      ElevatedButton.icon(
                        onPressed: _returnToCourses,
                        icon: const Icon(Icons.arrow_back, size: 16),
                        label: const Text('Back to Courses'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: const Color(0xFF6B7280),
                          side: const BorderSide(color: Color(0xFFE5E7EB)),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          elevation: 0,
                        ),
                      ),
                    ],
                  ),
                ),

                // Content area
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Course completion banner
                        if (_areAllModulesCompleted())
                          Container(
                            margin: const EdgeInsets.only(bottom: 24),
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFF059669), Color(0xFF047857)],
                              ),
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF059669).withValues(alpha: 0.3),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.2),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Icon(
                                    Icons.school,
                                    color: Colors.white,
                                    size: 24,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                const Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Course Complete!',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      SizedBox(height: 4),
                                      Text(
                                        'You\'ve completed all modules. Ready to take the final quiz?',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w400,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                ElevatedButton(
                                  onPressed: _viewCertificate,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.white,
                                    foregroundColor: const Color(0xFF059669),
                                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    elevation: 0,
                                  ),
                                  child: const Text(
                                    'Print Certificate',
                                    style: TextStyle(fontWeight: FontWeight.w600),
                                  ),
                                ),
                              ],
                            ),
                          ),

                        // Module header
                        Text(
                          _course.modules[_currentModuleIndex].title,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF111827),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Module content
                        _buildModuleContent(_course.modules[_currentModuleIndex]),

                        const SizedBox(height: 32),
                      ],
                    ),
                  ),
                ),

                // Bottom navigation
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    border: Border(
                      top: BorderSide(color: Color(0xFFE5E7EB), width: 1),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Previous button
                      ElevatedButton(
                        onPressed: _currentModuleIndex > 0
                            ? () {
                                setState(() {
                                  _currentModuleIndex--;
                                  _currentSlideIndex = 0;
                                });
                              }
                            : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: const Color(0xFF6B7280),
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                            side: const BorderSide(color: Color(0xFFD1D5DB)),
                          ),
                        ),
                        child: const Text('Previous'),
                      ),

                      // Center section with progress and mark complete button
                      Column(
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Module ${_currentModuleIndex + 1} of ${_course.modules.length}',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey[500],
                                ),
                              ),
                              const SizedBox(width: 16),
                              Text(
                                'Time: 00:15',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey[500],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          // Mark complete button
                          if (!_isModuleCompleted(_course.modules[_currentModuleIndex]))
                            ElevatedButton(
                              onPressed: () {
                                _markModuleComplete();
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF059669),
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(6),
                                ),
                              ),
                              child: const Text(
                                'Mark Complete',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                        ],
                      ),

                      // Next button or Take Quiz button
                      ElevatedButton(
                        onPressed: _currentModuleIndex < _course.modules.length - 1
                            ? () {
                                setState(() {
                                  _currentModuleIndex++;
                                  _currentSlideIndex = 0;
                                });
                              }
                            : _areAllModulesCompleted()
                                ? _startQuiz
                                : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _areAllModulesCompleted() && _currentModuleIndex == _course.modules.length - 1
                              ? const Color(0xFF059669)
                              : const Color(0xFF3B82F6),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: Text(
                          _currentModuleIndex < _course.modules.length - 1
                              ? 'Next'
                              : _areAllModulesCompleted()
                                  ? 'Take Quiz'
                                  : 'Complete All Modules First',
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModuleContent(CourseModule module) {
    // Try to parse content as slide JSON
    try {
      final contentMap = jsonDecode(module.content) as Map<String, dynamic>;
      if (contentMap.containsKey('slides') && contentMap['slides'] is List) {
        return _buildSlideContent(contentMap['slides'] as List);
      }
    } catch (e) {
      // Content is not valid JSON, fall back to traditional content
    }

    // Fall back to traditional content
    return _buildTraditionalContent(module);
  }

  Widget _buildSlideContent(List slides) {
    if (slides.isEmpty) return const Text('No slides available');

    if (_currentSlideIndex >= slides.length) {
      _currentSlideIndex = 0;
    }

    final currentSlide = slides[_currentSlideIndex] as Map<String, dynamic>;
    final headline = currentSlide['headline'] as String? ?? 'Untitled Slide';
    final imageUrl = currentSlide['image'] as String? ?? '';
    final content = currentSlide['content'] as String? ?? '';
    final speakerNote = currentSlide['speakerNote'] as String? ?? '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Slide navigation
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.grey[100],
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Slide ${_currentSlideIndex + 1} of ${slides.length}',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[700],
                  fontWeight: FontWeight.w500,
                ),
              ),
              Row(
                children: [
                  IconButton(
                    onPressed: _currentSlideIndex > 0 ? () {
                      setState(() {
                        _currentSlideIndex--;
                      });
                    } : null,
                    icon: const Icon(Icons.chevron_left, size: 20),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                  ),
                  IconButton(
                    onPressed: _currentSlideIndex < slides.length - 1 ? () {
                      setState(() {
                        _currentSlideIndex++;
                      });
                    } : null,
                    icon: const Icon(Icons.chevron_right, size: 20),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // Slide content - horizontal layout like your attached images
        Container(
          height: 500, // Fixed height for consistent layout
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Headline at the top
              Text(
                headline,
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF111827),
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 32),

              // Horizontal layout: Image on left, content on right
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Left side - Image (40% width)
                    if (imageUrl.isNotEmpty) ...[
                      Expanded(
                        flex: 4,
                        child: Container(
                          height: double.infinity,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.asset(
                              imageUrl,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  decoration: BoxDecoration(
                                    color: Colors.grey[200],
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Center(
                                    child: Icon(Icons.image_not_supported, 
                                      size: 50, 
                                      color: Colors.grey),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 40),
                    ],

                    // Right side - Content (60% width)
                    Expanded(
                      flex: 6,
                      child: Container(
                        height: double.infinity,
                        child: SingleChildScrollView(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Content paragraphs
                              ...content.split('\\n\\n').map((paragraph) {
                                if (paragraph.trim().isEmpty) return const SizedBox.shrink();

                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 20),
                                  child: Text(
                                    paragraph.trim(),
                                    style: const TextStyle(
                                      fontSize: 18,
                                      color: Color(0xFF374151),
                                      height: 1.7,
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                );
                              }),

                              // Speaker note (inline, not expandable for better layout)
                              if (speakerNote.isNotEmpty) ...[
                                const SizedBox(height: 24),
                                Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: Colors.blue[50],
                                    borderRadius: BorderRadius.circular(8),
                                    border: const Border(
                                      left: BorderSide(
                                        width: 4,
                                        color: Colors.blue,
                                      ),
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Icon(Icons.lightbulb_outline, 
                                            color: Colors.blue[700], 
                                            size: 18),
                                          const SizedBox(width: 8),
                                          Text(
                                            'Key Point',
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              color: Colors.blue[700],
                                              fontSize: 14,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        speakerNote,
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: Colors.blue[800],
                                          height: 1.4,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Slide indicators
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: slides.asMap().entries.map((entry) {
            final index = entry.key;
            final isActive = index == _currentSlideIndex;
            return Container(
              width: isActive ? 24 : 8,
              height: 8,
              margin: const EdgeInsets.symmetric(horizontal: 2),
              decoration: BoxDecoration(
                color: isActive ? const Color(0xFF3B82F6) : Colors.grey[300],
                borderRadius: BorderRadius.circular(4),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildTraditionalContent(CourseModule module) {
    // Fallback for non-slide content
    String description = 'Learn essential safety protocols and emergency procedures.';
    List<String> keyPoints = ['Key safety principles', 'Best practices', 'Emergency procedures'];

    switch (module.id) {
      case 'mod_1_1':
        description = 'Understanding safety hazards is the first step to preventing accidents on solar installation sites.';
        keyPoints = [
          'Fall hazards from working at height',
          'Electrical shock from live components',
          'Cuts and punctures from sharp materials',
          'Weather-related risks (heat, UV exposure)',
          'Heavy lifting and ergonomic injuries'
        ];
        break;
      case 'mod_1_2':
        description = 'Personal protective equipment (PPE) is your first line of defense against workplace hazards.';
        keyPoints = [
          'Hard hats for head protection',
          'Safety harnesses for fall protection',
          'Cut-resistant gloves for hand protection',
          'Safety glasses for eye protection',
          'Steel-toed boots for foot protection'
        ];
        break;
      case 'mod_1_3':
        description = 'Proper emergency procedures can save lives and prevent serious injuries.';
        keyPoints = [
          'Immediate response to electrical incidents',
          'First aid for cuts and falls',
          'Emergency contact procedures',
          'Evacuation routes and assembly points',
          'Incident reporting requirements'
        ];
        break;
    }

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            description,
            style: const TextStyle(
              fontSize: 16,
              color: Color(0xFF374151),
              height: 1.6,
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Key Learning Points:',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 16),
          ...keyPoints.map((point) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 6,
                  height: 6,
                  margin: const EdgeInsets.only(top: 8, right: 12),
                  decoration: const BoxDecoration(
                    color: Color(0xFF3B82F6),
                    shape: BoxShape.circle,
                  ),
                ),
                Expanded(
                  child: Text(
                    point,
                    style: const TextStyle(
                      fontSize: 15,
                      color: Color(0xFF374151),
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          )),
        ],
      ),
    );
  }
}