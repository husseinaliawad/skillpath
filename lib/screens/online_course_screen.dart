import 'package:flutter/material.dart';
import 'package:skillpath/models/online_course.dart';
import 'package:skillpath/services/online_course_service.dart';
import 'package:skillpath/screens/course_viewer_screen.dart';

class OnlineCourseScreen extends StatefulWidget {
  final String contractorId;

  const OnlineCourseScreen({super.key, required this.contractorId});

  @override
  State<OnlineCourseScreen> createState() => _OnlineCourseScreenState();
}

class _OnlineCourseScreenState extends State<OnlineCourseScreen> {
  List<OnlineCourse> _courses = [];
  List<CourseProgress> _progressList = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);

    await OnlineCourseService.instance.initialize();
    _courses = OnlineCourseService.instance.getAllCourses();
    _progressList =
        OnlineCourseService.instance.getContractorProgress(widget.contractorId);

    setState(() => _isLoading = false);
  }

  CourseProgress? _getProgress(String courseId) {
    return _progressList.where((p) => p.courseId == courseId).firstOrNull;
  }

  String _getProgressText(OnlineCourse course) {
    final progress = _getProgress(course.id);
    if (progress == null) return 'Not Started';
    if (progress.isCompleted) return 'Completed';

    final completedModules = progress.completedModules.length;
    final totalModules = course.modules.length;
    return '$completedModules/$totalModules Modules';
  }

  Color _getProgressColor(OnlineCourse course) {
    final progress = _getProgress(course.id);
    if (progress == null) return Colors.grey;
    if (progress.isCompleted) return Colors.green;
    return Colors.orange;
  }

  double _getProgressPercentage(OnlineCourse course) {
    final progress = _getProgress(course.id);
    if (progress == null) return 0.0;
    if (progress.isCompleted) return 1.0;

    return progress.completedModules.length / course.modules.length;
  }

  Widget _buildCourseCard(OnlineCourse course) {
    final progress = _getProgress(course.id);
    final progressPercentage = _getProgressPercentage(course);

    return Container(
      height: 500, // Further increased height for larger images
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20), // More rounded corners
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF184492).withValues(alpha: 0.15),
            blurRadius: 15,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => _startCourse(course),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Course Image - Full width with proper aspect ratio
              ClipRRect(
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(20)),
                child: SizedBox(
                  width: double.infinity,
                  height: 280, // Increased height for better visual impact
                  child: Stack(
                    children: [
                      Image(
                        image: course.imageUrl.startsWith('http')
                            ? NetworkImage(course.imageUrl)
                            : AssetImage(course.imageUrl) as ImageProvider,
                        width: double.infinity,
                        height: 280,
                        fit: BoxFit.cover,
                      ),
                      // Overlay gradient and content
                      Container(
                        width: double.infinity,
                        height: 280,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              Colors.black.withValues(alpha: 0.4),
                            ],
                          ),
                        ),
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Duration badge - Bigger
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.95),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.access_time,
                                    size: 16,
                                    color: Colors.grey[700],
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    '${course.estimatedMinutes} min',
                                    style: TextStyle(
                                      fontSize: 14, // Increased from 12
                                      fontWeight: FontWeight.w700,
                                      color: Colors.grey[700],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Spacer(),
                            // Progress indicator - Bigger
                            if (progress != null) ...[
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: _getProgressColor(course)
                                      .withValues(alpha: 0.95),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      progress.isCompleted
                                          ? Icons.check_circle
                                          : Icons.play_circle_filled,
                                      size: 16,
                                      color: Colors.white,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      _getProgressText(course),
                                      style: const TextStyle(
                                        fontSize: 14, // Increased from 12
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Course Content
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(20), // Increased padding
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        course.title,
                        style: const TextStyle(
                          fontSize: 20, // Increased from 16
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF184492),
                          height: 1.2,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 10), // Increased spacing
                      Expanded(
                        child: Text(
                          course.description,
                          style: TextStyle(
                            fontSize: 15, // Increased from 12
                            color: Colors.grey[600],
                            height: 1.4,
                          ),
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),

                      // Progress bar - Bigger
                      if (progress != null) ...[
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: Container(
                                height: 8, // Increased from 6
                                decoration: BoxDecoration(
                                  color: Colors.grey[200],
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: FractionallySizedBox(
                                  alignment: Alignment.centerLeft,
                                  widthFactor: progressPercentage,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [
                                          _getProgressColor(course),
                                          _getProgressColor(course)
                                              .withValues(alpha: 0.8),
                                        ],
                                      ),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              '${(progressPercentage * 100).round()}%',
                              style: TextStyle(
                                fontSize: 13, // Increased from 11
                                fontWeight: FontWeight.w700,
                                color: _getProgressColor(course),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                      ] else ...[
                        const SizedBox(height: 16),
                      ],

                      // Action button - Bigger
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () => _startCourse(course),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF184492),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                                vertical: 14), // Increased padding
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            elevation: 3,
                          ),
                          child: const Text(
                            'Start Course',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _startCourse(OnlineCourse course) async {
    // Start course progress if not already started
    await OnlineCourseService.instance
        .startCourse(course.id, widget.contractorId);

    if (!mounted) return;

    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CourseViewerScreen(
          course: course,
          contractorId: widget.contractorId,
        ),
      ),
    );

    // Refresh data if course was completed or progress changed
    if (result == true) {
      _loadData();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Online Training',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: const Color(0xFF184492),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF184492)),
              ),
            )
          : RefreshIndicator(
              onRefresh: _loadData,
              child: Container(
                decoration: const BoxDecoration(
                  color: Color(0xFFF8F9FA),
                ),
                child: _courses.isEmpty
                    ? const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.school,
                              size: 80,
                              color: Colors.grey,
                            ),
                            SizedBox(height: 16),
                            Text(
                              'No courses available',
                              style: TextStyle(
                                fontSize: 18,
                                color: Colors.grey,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      )
                    : SingleChildScrollView(
                        padding: const EdgeInsets.all(24), // Increased padding
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Available Courses',
                              style: TextStyle(
                                fontSize: 28, // Much bigger title
                                fontWeight: FontWeight.w800,
                                color: const Color(0xFF184492),
                                letterSpacing: -0.5,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Complete these training courses to enhance your skills and knowledge.',
                              style: TextStyle(
                                color: Colors.grey[600],
                                fontSize: 18, // Increased from 16
                                fontWeight: FontWeight.w500,
                                height: 1.4,
                              ),
                            ),
                            const SizedBox(height: 32), // Increased spacing

                            // Grid layout for courses
                            LayoutBuilder(
                              builder: (context, constraints) {
                                // Calculate number of columns based on screen width
                                int crossAxisCount = 1;
                                if (constraints.maxWidth > 1200) {
                                  crossAxisCount = 3;
                                } else if (constraints.maxWidth > 800) {
                                  crossAxisCount = 2;
                                }

                                return GridView.builder(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  gridDelegate:
                                      SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: crossAxisCount,
                                    childAspectRatio:
                                        0.75, // Adjusted for taller cards
                                    crossAxisSpacing: 20, // Increased spacing
                                    mainAxisSpacing: 24, // Increased spacing
                                  ),
                                  itemCount: _courses.length,
                                  itemBuilder: (context, index) {
                                    return _buildCourseCard(_courses[index]);
                                  },
                                );
                              },
                            ),
                          ],
                        ),
                      ),
              ),
            ),
    );
  }
}
