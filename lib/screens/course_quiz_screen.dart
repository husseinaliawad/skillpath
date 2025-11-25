import 'dart:async';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:skillpath/models/online_course.dart';
import 'package:skillpath/services/online_course_service.dart';
import 'package:skillpath/services/certificate_service.dart';
import 'package:skillpath/screens/certificate_view_screen.dart';
import 'package:skillpath/utils/download_helper.dart'
    if (dart.library.html) 'package:skillpath/utils/download_helper_web.dart'
    if (dart.library.io) 'package:skillpath/utils/download_helper_io.dart';

class CourseQuizScreen extends StatefulWidget {
  final OnlineCourse course;
  final String contractorId;

  const CourseQuizScreen({
    super.key,
    required this.course,
    required this.contractorId,
  });

  @override
  State<CourseQuizScreen> createState() => _CourseQuizScreenState();
}

class _CourseQuizScreenState extends State<CourseQuizScreen> {
  CourseQuiz? _quiz;
  int _currentQuestionIndex = 0;
  Map<String, int> _selectedAnswers = {};
  bool _isLoading = true;
  Timer? _timer;
  int _remainingSeconds = 0;
  bool _quizCompleted = false;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _loadQuiz();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _loadQuiz() async {
    setState(() => _isLoading = true);
    
    _quiz = OnlineCourseService.instance.getCourseQuiz(widget.course.id);
    
    if (_quiz != null) {
      _remainingSeconds = _quiz!.timeLimit * 60; // Convert minutes to seconds
      _startTimer();
    }
    
    setState(() => _isLoading = false);
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 0) {
        setState(() {
          _remainingSeconds--;
        });
      } else {
        _submitQuiz();
      }
    });
  }

  String _formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  void _selectAnswer(int answerIndex) {
    if (_quizCompleted || _quiz == null) return;
    
    setState(() {
      _selectedAnswers[_quiz!.questions[_currentQuestionIndex].id] = answerIndex;
    });
    
    HapticFeedback.selectionClick();
  }

  void _nextQuestion() {
    if (_currentQuestionIndex < _quiz!.questions.length - 1) {
      setState(() {
        _currentQuestionIndex++;
      });
    }
  }

  void _previousQuestion() {
    if (_currentQuestionIndex > 0) {
      setState(() {
        _currentQuestionIndex--;
      });
    }
  }

  Future<void> _downloadCertificate(Uint8List certificateBytes) async {
    try {
      final fileName = 'Certificate_${widget.course.title.replaceAll(' ', '_')}_${DateTime.now().millisecondsSinceEpoch}.pdf';
      await downloadFile(certificateBytes, fileName);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Row(
              children: [
                Icon(Icons.check_circle, color: Colors.white),
                SizedBox(width: 8),
                Text('Certificate downloaded successfully!'),
              ],
            ),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.error, color: Colors.white),
                const SizedBox(width: 8),
                Expanded(child: Text('Failed to download certificate: $e')),
              ],
            ),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    }
  }

  Future<void> _submitQuiz() async {
    if (_isSubmitting || _quiz == null) return;
    
    setState(() {
      _isSubmitting = true;
      _quizCompleted = true;
    });
    
    _timer?.cancel();
    
    // Calculate results
    int correctAnswers = 0;
    for (final question in _quiz!.questions) {
      final selectedAnswer = _selectedAnswers[question.id];
      if (selectedAnswer == question.correctAnswerIndex) {
        correctAnswers++;
      }
    }
    
    final score = correctAnswers;
    final totalQuestions = _quiz!.questions.length;
    final percentage = (score / totalQuestions * 100).round();
    final passed = percentage >= _quiz!.passingScore;
    
    // Save quiz results
    final quizResults = {
      'score': score,
      'totalQuestions': totalQuestions,
      'percentage': percentage,
      'passed': passed,
      'completedAt': DateTime.now().millisecondsSinceEpoch,
      'timeSpent': (_quiz!.timeLimit * 60) - _remainingSeconds,
      'answers': _selectedAnswers,
    };
    
    await OnlineCourseService.instance.completeQuiz(
      widget.course.id,
      widget.contractorId,
      quizResults,
    );
    
    // Generate and save certificate if passed
    Uint8List? certificateBytes;
    if (passed) {
      try {
        certificateBytes = await CertificateService().generateOnlineCourseCertificate(
          contractorName: 'Course Participant', // This should come from user data
          contractorIdNumber: widget.contractorId,
          courseTitle: widget.course.title,
          quizScore: percentage,
          certificateNumber: 'CERT-${DateTime.now().millisecondsSinceEpoch}',
        );
      } catch (e) {
        print('Error generating certificate: $e');
      }
    }
    
    // Show results
    if (mounted) {
      _showResultsDialog(passed, percentage, score, totalQuestions, certificateBytes);
    }
  }

  void _showResultsDialog(bool passed, int percentage, int score, int totalQuestions, Uint8List? certificateBytes) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: passed 
                      ? [Colors.green, Colors.green[700]!]
                      : [Colors.red, Colors.red[700]!],
                ),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                passed ? Icons.check_circle : Icons.cancel,
                color: Colors.white,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              passed ? 'Quiz Passed!' : 'Quiz Failed',
              style: TextStyle(
                color: passed ? Colors.green : Colors.red,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Your Score: $score/$totalQuestions ($percentage%)',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Passing Score: ${_quiz!.passingScore}%',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
            if (passed) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.green.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.card_membership, color: Colors.green, size: 20),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'Congratulations! Your certificate is ready. Click the download button below to save it.',
                        style: TextStyle(
                          color: Colors.green,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ] else ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.orange.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.orange.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info, color: Colors.orange, size: 20),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'You can retake the course and quiz at any time.',
                        style: TextStyle(
                          color: Colors.orange,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
        actions: [
          if (passed && certificateBytes != null) ...[
            ElevatedButton.icon(
              onPressed: () => _downloadCertificate(certificateBytes!),
              icon: const Icon(Icons.download, size: 18),
              label: const Text('Download Certificate'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
          ],
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context); // Close dialog
              Navigator.pop(context, true); // Return to course list
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF184492),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('Continue'),
          ),
        ],
      ),
    );
  }

  Widget _buildQuestionCard(CourseQuizQuestion question) {
    final selectedAnswer = _selectedAnswers[question.id];
    
    return Container(
      margin: const EdgeInsets.all(20),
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
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Question header
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF184492), Color(0xFF2E5A8A)],
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${_currentQuestionIndex + 1}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Question ${_currentQuestionIndex + 1} of ${_quiz!.questions.length}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF184492),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            
            // Question text
            Text(
              question.question,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Color(0xFF184492),
                height: 1.4,
              ),
            ),
            const SizedBox(height: 24),
            
            // Answer options
            ...question.options.asMap().entries.map((entry) {
              final index = entry.key;
              final option = entry.value;
              final isSelected = selectedAnswer == index;
              
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                child: Material(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => _selectAnswer(index),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: isSelected 
                            ? const Color(0xFF184492).withValues(alpha: 0.1)
                            : Colors.grey[50],
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected 
                              ? const Color(0xFF184492)
                              : Colors.grey[300]!,
                          width: isSelected ? 2 : 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              color: isSelected 
                                  ? const Color(0xFF184492)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isSelected 
                                    ? const Color(0xFF184492)
                                    : Colors.grey[400]!,
                                width: 2,
                              ),
                            ),
                            child: isSelected
                                ? const Icon(
                                    Icons.check,
                                    color: Colors.white,
                                    size: 16,
                                  )
                                : null,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              option,
                              style: TextStyle(
                                fontSize: 16,
                                color: isSelected 
                                    ? const Color(0xFF184492)
                                    : Colors.grey[700],
                                fontWeight: isSelected 
                                    ? FontWeight.w600 
                                    : FontWeight.normal,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading || _quiz == null) {
      return Scaffold(
        appBar: AppBar(
          title: Text(
            'Quiz - ${widget.course.title}',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          backgroundColor: const Color(0xFF184492),
          elevation: 0,
          iconTheme: const IconThemeData(color: Colors.white),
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
        title: Text(
          'Quiz - ${widget.course.title}',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: const Color(0xFF184492),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          // Timer
          Container(
            margin: const EdgeInsets.only(right: 16, top: 8, bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: _remainingSeconds < 300 // Less than 5 minutes
                  ? Colors.red[700]
                  : Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.access_time,
                  color: Colors.white,
                  size: 16,
                ),
                const SizedBox(width: 4),
                Text(
                  _formatTime(_remainingSeconds),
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
      body: Container(
        decoration: const BoxDecoration(
          color: Color(0xFFF8F9FA),
        ),
        child: Column(
          children: [
            // Progress indicator
            Container(
              padding: const EdgeInsets.all(20),
              color: Colors.white,
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: LinearProgressIndicator(
                          value: (_currentQuestionIndex + 1) / _quiz!.questions.length,
                          backgroundColor: Colors.grey[300],
                          valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF184492)),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Text(
                        '${_currentQuestionIndex + 1}/${_quiz!.questions.length}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF184492),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Text(
                        'Passing Score: ${_quiz!.passingScore}%',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                      const Spacer(),
                      Text(
                        'Time Limit: ${_quiz!.timeLimit} minutes',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            
            // Question content
            Expanded(
              child: SingleChildScrollView(
                child: _buildQuestionCard(_quiz!.questions[_currentQuestionIndex]),
              ),
            ),
            
            // Navigation buttons
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 10,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  if (_currentQuestionIndex > 0) ...[
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _previousQuestion,
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          side: const BorderSide(color: Color(0xFF184492)),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.arrow_back, size: 18),
                            SizedBox(width: 8),
                            Text('Previous', style: TextStyle(fontSize: 16)),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                  ],
                  
                  Expanded(
                    flex: _currentQuestionIndex > 0 ? 1 : 2,
                    child: ElevatedButton(
                      onPressed: _currentQuestionIndex < _quiz!.questions.length - 1
                          ? _nextQuestion
                          : _selectedAnswers.length == _quiz!.questions.length
                              ? _submitQuiz
                              : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF184492),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: 2,
                      ),
                      child: _isSubmitting
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  _currentQuestionIndex < _quiz!.questions.length - 1
                                      ? 'Next'
                                      : 'Submit Quiz',
                                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                                ),
                                if (_currentQuestionIndex < _quiz!.questions.length - 1)
                                  const SizedBox(width: 8),
                                if (_currentQuestionIndex < _quiz!.questions.length - 1)
                                  const Icon(Icons.arrow_forward, size: 18),
                              ],
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}