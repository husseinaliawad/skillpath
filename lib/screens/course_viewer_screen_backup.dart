import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:convert';
import 'package:skillpath/models/online_course.dart';
import 'package:skillpath/services/online_course_service.dart';
import 'package:skillpath/services/certificate_service.dart';
import 'package:skillpath/screens/course_quiz_screen.dart';
import 'package:skillpath/screens/certificate_view_screen.dart';
import 'package:skillpath/utils/download_helper.dart'
if (dart.library.html) 'package:skillpath/utils/download_helper_web.dart'
if (dart.library.io) 'package:skillpath/utils/download_helper_io.dart';

class CourseViewerScreen extends StatefulWidget {
final OnlineCourse course;
final String contractorId;

const CourseViewerScreen({
super.key,
required this.course,
required this.contractorId,
});

@override
State<CourseViewerScreen> createState() => _CourseViewerScreenState();
}

class _CourseViewerScreenState extends State<CourseViewerScreen> {
int _currentModuleIndex = 0;
int _currentSlideIndex = 0;
CourseProgress? _progress;
bool _isLoading = true;
bool _isSidebarCollapsed = false;

@override
void initState() {
super.initState();
_loadProgress();
}

Future<void> _loadProgress() async {
setState(() => _isLoading = true);

_progress = OnlineCourseService.instance.getProgress(widget.course.id, widget.contractorId);

// Start at first incomplete module
if (_progress != null) {
for (int i = 0; i < widget.course.modules.length; i++) {
if (!_progress!.completedModules.contains(widget.course.modules[i].id)) {
_currentModuleIndex = i;
break;
}
}
}

setState(() => _isLoading = false);
}

Future<void> _completeModule(CourseModule module) async {
if (_progress == null) return;

await OnlineCourseService.instance.completeModule(
widget.course.id,
widget.contractorId,
module.id,
);

// Refresh progress
_progress = OnlineCourseService.instance.getProgress(widget.course.id, widget.contractorId);
setState(() {});

// Provide feedback
HapticFeedback.lightImpact();
ScaffoldMessenger.of(context).showSnackBar(
SnackBar(
content: Text('Module "${module.title}" completed!'),
backgroundColor: Colors.green,
behavior: SnackBarBehavior.floating,
shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
margin: const EdgeInsets.all(16),
),
);
}

Future<void> _markModuleComplete() async {
// Mark current module and all previous modules as complete
for (int i = 0; i <= _currentModuleIndex; i++) {
if (i < widget.course.modules.length) {
final module = widget.course.modules[i];
if (!_isModuleCompleted(module)) {
await OnlineCourseService.instance.completeModule(
widget.course.id,
widget.contractorId,
module.id,
);
}
}
}

// Refresh progress
_progress = OnlineCourseService.instance.getProgress(widget.course.id, widget.contractorId);
setState(() {});

// Provide feedback
HapticFeedback.lightImpact();
ScaffoldMessenger.of(context).showSnackBar(
SnackBar(
content: Text('Module "${widget.course.modules[_currentModuleIndex].title}" completed!'),
backgroundColor: Colors.green,
behavior: SnackBarBehavior.floating,
shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
margin: const EdgeInsets.all(16),
),
);
}

bool _isModuleCompleted(CourseModule module) {
return _progress?.completedModules.contains(module.id) ?? false;
}

bool _areAllModulesCompleted() {
if (_progress == null) return false;
return widget.course.modules.every((module) => _progress!.completedModules.contains(module.id));
}



Future<void> _startQuiz() async {
final result = await Navigator.push(
context,
MaterialPageRoute(
builder: (context) => CourseQuizScreen(
course: widget.course,
contractorId: widget.contractorId,
),
),
);

if (result == true) {
setState(() {}); // Refresh to show updated quiz results
}
}

Future<void> _downloadCertificate() async {
try {
// Check if running in production (not Dreamflow preview)
const isDreamflowPreview = bool.fromEnvironment('DREAMFLOW_PREVIEW', defaultValue: false);

if (isDreamflowPreview || kDebugMode) {
// In development/preview mode, show a message instead of downloading
ScaffoldMessenger.of(context).showSnackBar(
const SnackBar(
content: Text('Certificate download is only available in production builds'),
backgroundColor: Colors.orange,
duration: Duration(seconds: 3),
),
);
return;
}

// Show loading
showDialog(
context: context,
barrierDismissible: false,
builder: (context) => const Center(
child: CircularProgressIndicator(),
),
);

// Get quiz results for certificate generation
final quizResults = await OnlineCourseService.instance.getQuizResults(widget.course.id, widget.contractorId);
if (quizResults == null) {
Navigator.pop(context); // Close loading dialog
throw Exception('No quiz results found');
}

// Generate certificate bytes
final certificateBytes = await CertificateService().generateOnlineCourseCertificateBytes(
contractorName: 'Course Participant', // This should come from user data
contractorIdNumber: widget.contractorId,
courseTitle: widget.course.title,
quizScore: quizResults['percentage'],
certificateNumber: 'CERT-${DateTime.now().millisecondsSinceEpoch}',
);

// Download the certificate
final fileName = 'certificate_${widget.course.title.replaceAll(' ', '_')}.pdf';
await downloadFile(certificateBytes, fileName);

Navigator.pop(context); // Close loading dialog

// Show success message
ScaffoldMessenger.of(context).showSnackBar(
SnackBar(
content: Text(kIsWeb
? 'Certificate download started! Check your Downloads folder.'
: 'Certificate saved to device storage'),
backgroundColor: Colors.green,
duration: const Duration(seconds: 3),
),
);

} catch (e) {
Navigator.pop(context); // Close loading dialog
ScaffoldMessenger.of(context).showSnackBar(
SnackBar(
content: Text('Failed to download certificate: $e'),
backgroundColor: Colors.red,
),
);
}
}

Widget _buildSidebar() {
return Container(
width: _isSidebarCollapsed ? 60 : 280,
decoration: const BoxDecoration(
color: Colors.white,
border: Border(
right: BorderSide(color: Color(0xFFE5E7EB), width: 1),
),
),
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
// Sidebar header
Container(
padding: const EdgeInsets.all(20),
child: _isSidebarCollapsed
? const Icon(Icons.menu_book, color: Color(0xFF184492))
: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
const Text(
'Safety Training Module',
style: TextStyle(
fontSize: 18,
fontWeight: FontWeight.bold,
color: Color(0xFF111827),
),
),
const SizedBox(height: 4),
Text(
'Learn essential safety protocols and emergency procedures',
style: TextStyle(
fontSize: 13,
color: Colors.grey[600],
),
),
],
),
),

// Module list
Expanded(
child: ListView.builder(
padding: const EdgeInsets.symmetric(horizontal: 12),
itemCount: widget.course.modules.length,
itemBuilder: (context, index) {
final module = widget.course.modules[index];
final isCompleted = _isModuleCompleted(module);
final isSelected = index == _currentModuleIndex;

return Container(
margin: const EdgeInsets.only(bottom: 4),
child: Material(
borderRadius: BorderRadius.circular(8),
color: isSelected ? const Color(0xFFF3F4F6) : Colors.transparent,
child: InkWell(
onTap: () {
setState(() {
_currentModuleIndex = index;
_currentSlideIndex = 0; // Reset to first slide when changing modules
});
},
borderRadius: BorderRadius.circular(8),
child: Padding(
padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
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
);
}

Widget _buildMainContent() {
final currentModule = widget.course.modules[_currentModuleIndex];
final allCompleted = _areAllModulesCompleted();

if (allCompleted && _currentModuleIndex >= widget.course.modules.length - 1) {
return _buildCompletionScreen();
}

return Column(
children: [
// Header with progress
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
width: 60,
height: 60,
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
? _progress!.completedModules.length / widget.course.modules.length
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
],
),
),

// Content area
Expanded(
child: Container(
color: const Color(0xFFF9FAFB),
child: Row(
children: [
// Main content
Expanded(
child: SingleChildScrollView(
padding: const EdgeInsets.all(24),
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
// Module title
Text(
currentModule.title,
style: const TextStyle(
fontSize: 24,
fontWeight: FontWeight.bold,
color: Color(0xFF111827),
),
),

const SizedBox(height: 16),

// Module content
_buildModuleContent(currentModule),

const SizedBox(height: 32),
],
),
),
),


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
_currentSlideIndex = 0; // Reset to first slide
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
'Module ${_currentModuleIndex + 1} of ${widget.course.modules.length}',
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
// Mark complete button (centered in bottom nav) - show on any incomplete module
if (!_isModuleCompleted(widget.course.modules[_currentModuleIndex]))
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

// Next button
ElevatedButton(
onPressed: _currentModuleIndex < widget.course.modules.length - 1
? () {
setState(() {
_currentModuleIndex++;
_currentSlideIndex = 0; // Reset to first slide
});
}
: _areAllModulesCompleted()
? () => _startQuiz()
: null,
style: ElevatedButton.styleFrom(
backgroundColor: const Color(0xFF3B82F6),
foregroundColor: Colors.white,
padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
shape: RoundedRectangleBorder(
borderRadius: BorderRadius.circular(8),
),
),
child: Text(
_currentModuleIndex < widget.course.modules.length - 1
? 'Next'
: _areAllModulesCompleted()
? 'Take Quiz'
: 'Next'
),
),
],
),
),

// Footer
Container(
padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
color: const Color(0xFFF9FAFB),
child: Row(
children: [
Text(
'Progress saved locally',
style: TextStyle(
fontSize: 12,
color: Colors.grey[500],
),
),
],
),
),
],
);
}

Widget _buildModuleContent(CourseModule module) {
try {
// Try to parse as slide content first
final content = module.content.trim();
if (content.startsWith('{') && content.contains('"slides"')) {
final slideData = json.decode(content) as Map<String, dynamic>;
final slides = slideData['slides'] as List<dynamic>;

return _buildSlidePresentation(slides);
}
} catch (e) {
// If JSON parsing fails, fall back to original content rendering
}

// Fallback to original bullet-point content for older modules
return _buildTraditionalContent(module);
}

Widget _buildSlidePresentation(List<dynamic> slides) {
if (slides.isEmpty) return const Text('No slides available');

// Ensure current slide index is valid
if (_currentSlideIndex >= slides.length) {
_currentSlideIndex = 0;
}

final currentSlide = slides[_currentSlideIndex] as Map<String, dynamic>;
final headline = currentSlide['headline'] as String? ?? 'Untitled Slide';
final imageUrl = currentSlide['image'] as String? ?? '';
final content = currentSlide['content'] as String? ?? '';
final speakerNote = currentSlide['speakerNote'] as String? ?? '';
final altText = currentSlide['altText'] as String? ?? '';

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
description = 'Solar panels generate electricity when exposed to light, creating potential electrical hazards during installation.';
keyPoints = [
'Panels produce DC voltage even in low light',
'String voltages can exceed 600V DC',
'Arc flash potential during connections',
'Ground fault and equipment grounding',
'Lockout/tagout procedures for maintenance'
];
break;
case 'mod_1_3':
description = 'Fall protection systems are mandatory for work at heights above 6 feet.';
keyPoints = [
'Full-body harness with proper fitting',
'Shock-absorbing lanyard or SRL',
'Anchor points rated for 5,000 lbs minimum',
'Daily equipment inspection required',
'Rescue plan must be established'
];
break;
case 'mod_1_4':
description = 'Proper equipment handling and ladder safety prevent the majority of installation injuries.';
keyPoints = [
'Team lifting for heavy solar panels',
'4:1 ladder setup ratio (height to base)',
'Maintain 3-point contact on ladders',
'Inspect equipment before each use',
'Secure tools to prevent dropping'
];
break;
}

return Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Text(
description,
style: TextStyle(
fontSize: 17,
color: Colors.grey[700],
height: 1.6,
fontWeight: FontWeight.w400,
),
),
const SizedBox(height: 24),
Text(
'Key Points:',
style: const TextStyle(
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
margin: const EdgeInsets.only(top: 6),
width: 6,
height: 6,
decoration: const BoxDecoration(
color: Color(0xFF3B82F6),
shape: BoxShape.circle,
),
),
const SizedBox(width: 12),
Expanded(
child: Text(
point,
style: const TextStyle(
fontSize: 16,
color: Color(0xFF111827),
height: 1.5,
),
),
),
],
),
)),
],
);
}

Widget _buildCompletionScreen() {
return FutureBuilder<Map<String, dynamic>?>(
future: OnlineCourseService.instance.getQuizResults(widget.course.id, widget.contractorId),
builder: (context, snapshot) {
final quizProgress = snapshot.data;
final quizCompleted = quizProgress != null;
final quizPassed = quizCompleted && (quizProgress?['passed'] == true);

return _buildCompletionContent(quizCompleted, quizPassed, quizProgress);
},
);
}

Widget _buildCompletionContent(bool quizCompleted, bool quizPassed, Map<String, dynamic>? quizProgress) {

return Center(
child: Padding(
padding: const EdgeInsets.all(24),
child: Column(
mainAxisAlignment: MainAxisAlignment.center,
children: [
Container(
padding: const EdgeInsets.all(24),
decoration: BoxDecoration(
gradient: LinearGradient(
colors: quizPassed
? [Colors.green, Colors.green[700]!]
: [const Color(0xFF184492), const Color(0xFF2E5A8A)],
),
borderRadius: BorderRadius.circular(50),
),
child: Icon(
quizPassed ? Icons.card_membership : Icons.school,
size: 48,
color: Colors.white,
),
),
const SizedBox(height: 24),
Text(
quizPassed ? 'Certification Complete!' : 'Course Completed!',
style: TextStyle(
fontSize: 24,
fontWeight: FontWeight.bold,
color: quizPassed ? Colors.green : const Color(0xFF184492),
),
),
const SizedBox(height: 12),
Text(
quizPassed
? 'You have successfully passed the safety training and earned your certificate!'
: 'Congratulations! You have completed all modules in "${widget.course.title}".',
textAlign: TextAlign.center,
style: TextStyle(
fontSize: 16,
color: Colors.grey[600],
height: 1.4,
),
),
const SizedBox(height: 32),

if (!quizCompleted) ...[
SizedBox(
width: double.infinity,
child: ElevatedButton(
onPressed: _startQuiz,
style: ElevatedButton.styleFrom(
backgroundColor: const Color(0xFF184492),
foregroundColor: Colors.white,
padding: const EdgeInsets.symmetric(vertical: 16),
shape: RoundedRectangleBorder(
borderRadius: BorderRadius.circular(12),
),
),
child: const Text('Take Quiz', style: TextStyle(fontSize: 16)),
),
),
] else if (quizPassed) ...[
// Quiz passed - show certificate options
Container(
padding: const EdgeInsets.all(20),
decoration: BoxDecoration(
color: Colors.green.withValues(alpha: 0.1),
borderRadius: BorderRadius.circular(12),
border: Border.all(color: Colors.green.withValues(alpha: 0.3)),
),
child: Column(
children: [
Row(
children: [
const Icon(Icons.check_circle, color: Colors.green),
const SizedBox(width: 12),
Expanded(
child: Text(
'Quiz Score: ${quizProgress?['score']}/${quizProgress?['totalQuestions']} (${quizProgress?['percentage']}%)',
style: const TextStyle(
color: Colors.green,
fontWeight: FontWeight.w600,
),
),
),
],
),
],
),
),
const SizedBox(height: 20),
SizedBox(
width: double.infinity,
child: ElevatedButton.icon(
onPressed: _downloadCertificate,
style: ElevatedButton.styleFrom(
backgroundColor: Colors.green,
foregroundColor: Colors.white,
padding: const EdgeInsets.symmetric(vertical: 16),
shape: RoundedRectangleBorder(
borderRadius: BorderRadius.circular(12),
),
),
icon: const Icon(Icons.download),
label: const Text('Download Certificate', style: TextStyle(fontSize: 16)),
),
),
const SizedBox(height: 12),
OutlinedButton(
onPressed: () {
Navigator.pushReplacement(
context,
MaterialPageRoute(
builder: (context) => CertificateViewScreen(
contractorId: widget.contractorId,
),
),
);
},
style: OutlinedButton.styleFrom(
padding: const EdgeInsets.symmetric(vertical: 16),
shape: RoundedRectangleBorder(
borderRadius: BorderRadius.circular(12),
),
side: const BorderSide(color: Colors.green),
),
child: const Text('View Certificate', style: TextStyle(color: Colors.green, fontSize: 16)),
),
] else ...[
// Quiz failed - show retry option
Container(
padding: const EdgeInsets.all(20),
decoration: BoxDecoration(
color: Colors.red.withValues(alpha: 0.1),
borderRadius: BorderRadius.circular(12),
border: Border.all(color: Colors.red.withValues(alpha: 0.3)),
),
child: Column(
children: [
Row(
children: [
const Icon(Icons.cancel, color: Colors.red),
const SizedBox(width: 12),
Expanded(
child: Text(
'Quiz Score: ${quizProgress?['score']}/${quizProgress?['totalQuestions']} (${quizProgress?['percentage']}%) - Below passing score of 70%',
style: const TextStyle(
color: Colors.red,
fontWeight: FontWeight.w600,
),
),
),
],
),
],
),
),
const SizedBox(height: 20),
SizedBox(
width: double.infinity,
child: ElevatedButton(
onPressed: _startQuiz,
style: ElevatedButton.styleFrom(
backgroundColor: Colors.orange,
foregroundColor: Colors.white,
padding: const EdgeInsets.symmetric(vertical: 16),
shape: RoundedRectangleBorder(
borderRadius: BorderRadius.circular(12),
),
),
child: const Text('Retake Quiz', style: TextStyle(fontSize: 16)),
),
),
],

const SizedBox(height: 20),
TextButton(
onPressed: () => Navigator.pop(context),
child: const Text('Back to Course List'),
),
],
),
),
);
}

@override
Widget build(BuildContext context) {
if (_isLoading) {
return Scaffold(
appBar: AppBar(
title: Text(widget.course.title),
backgroundColor: const Color(0xFF184492),
foregroundColor: Colors.white,
),
body: const Center(
child: CircularProgressIndicator(
valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF184492)),
),
),
);
}

return Scaffold(
appBar: AppBar(
title: const Text(
'Safety Training Module',
style: TextStyle(
fontSize: 16,
fontWeight: FontWeight.w600,
),
),
backgroundColor: Colors.white,
foregroundColor: const Color(0xFF111827),
elevation: 0,
leading: IconButton(
onPressed: () => Navigator.pop(context),
icon: const Icon(Icons.arrow_back, color: Color(0xFF111827)),
),
actions: [
Container(
margin: const EdgeInsets.only(right: 16),
child: Row(
mainAxisSize: MainAxisSize.min,
children: [
Text(
'Status',
style: TextStyle(
fontSize: 12,
color: Colors.grey[600],
),
),
const SizedBox(width: 8),
Container(
padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
decoration: BoxDecoration(
color: const Color(0xFF3B82F6),
borderRadius: BorderRadius.circular(16),
),
child: const Text(
'In progress',
style: TextStyle(
color: Colors.white,
fontSize: 12,
fontWeight: FontWeight.w500,
),
),
),
],
),
),
],
),
body: Container(
color: const Color(0xFFF9FAFB),
child: Row(
children: [
_buildSidebar(),
Expanded(child: _buildMainContent()),
],
),
),
);
}
}