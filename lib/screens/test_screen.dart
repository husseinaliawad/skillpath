import 'package:flutter/material.dart';
import 'package:skillpath/models/test.dart';
import 'package:skillpath/models/user.dart';
import 'package:skillpath/services/test_service.dart';
import 'package:skillpath/services/application_service.dart';
import 'package:skillpath/services/question_bank_service.dart';

class TestScreen extends StatefulWidget {
  final String contractorId;

  const TestScreen({
    super.key,
    required this.contractorId,
  });

  @override
  State<TestScreen> createState() => _TestScreenState();
}

class _TestScreenState extends State<TestScreen> {
  List<TestQuestion> _questions = [];
  List<int?> _selectedAnswers = [];
  int _currentQuestionIndex = 0;
  bool _isLoading = true;
  bool _isSubmitting = false;
  bool _testCompleted = false;
  TestResult? _testResult;

  @override
  void initState() {
    super.initState();
    _loadQuestions();
  }

  Future<void> _loadQuestions() async {
    setState(() => _isLoading = true);
    
    try {
      // Get contractor's profile to find booked session
      final profile = await ApplicationService().getApplicationByUserId(widget.contractorId);
      final sessionId = profile?.bookedSessionId;
      
      List<TestQuestion> questions;
      String? templateName;
      
      if (sessionId != null) {
        // Get the session details
        final sessions = await TestService().getAllTestSessions();
        final session = sessions.where((s) => s.id == sessionId).firstOrNull;
        
        if (session?.testTemplateId != null) {
          // Get the template details for UI display
          final questionBank = QuestionBankService();
          final template = questionBank.testTemplates.where((t) => t.id == session!.testTemplateId).firstOrNull;
          templateName = template?.name;
          
          // Use template-specific questions
          questions = await TestService().getQuestionsFromTemplate(session!.testTemplateId!);
          print('Loaded ${questions.length} questions from template: ${template?.name}');
        } else {
          // Session exists but no template specified - use random questions
          questions = await TestService().getRandomQuestions(count: 10);
          print('Session found but no template specified, using random questions');
        }
      } else {
        // No session booked, use random questions
        questions = await TestService().getRandomQuestions(count: 10);
        print('No session booked, using random questions');
      }
      
      setState(() {
        _questions = questions;
        _selectedAnswers = List.filled(questions.length, null);
        _isLoading = false;
      });
      
      // Show template info to user if available
      if (templateName != null && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Test loaded: $templateName (${questions.length} questions)'),
            backgroundColor: Colors.blue,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      setState(() => _isLoading = false);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to load test: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _selectAnswer(int answerIndex) {
    setState(() {
      _selectedAnswers[_currentQuestionIndex] = answerIndex;
    });
  }

  void _nextQuestion() {
    if (_currentQuestionIndex < _questions.length - 1) {
      setState(() => _currentQuestionIndex++);
    }
  }

  void _previousQuestion() {
    if (_currentQuestionIndex > 0) {
      setState(() => _currentQuestionIndex--);
    }
  }

  void _goToQuestion(int index) {
    setState(() => _currentQuestionIndex = index);
  }

  bool get _canSubmit {
    return _selectedAnswers.every((answer) => answer != null);
  }

  Future<void> _submitTest() async {
    if (!_canSubmit) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please answer all questions before submitting'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final shouldSubmit = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Submit Test'),
        content: const Text(
          'Are you sure you want to submit your test? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Submit'),
          ),
        ],
      ),
    );

    if (shouldSubmit != true) return;

    setState(() => _isSubmitting = true);

    try {
      // Get the contractor's current session before submitting test
      final profile = await ApplicationService().getApplicationByUserId(widget.contractorId);
      final currentSessionId = profile?.bookedSessionId;
      
      final result = await TestService().submitTest(
        contractorId: widget.contractorId,
        questions: _questions,
        selectedAnswers: _selectedAnswers.cast<int>(),
        sessionId: currentSessionId,
      );

      // Update application status
      await ApplicationService().updateApplicationStatus(
        applicationId: widget.contractorId,
        status: ApplicationStatus.testCompleted,
      );

      setState(() {
        _testResult = result;
        _testCompleted = true;
        _isSubmitting = false;
      });

      // Update contractor profile with test attempt
      if (profile != null) {
        // Add this test attempt to the list
        final updatedAttempts = List<String>.from(profile.testAttemptIds)..add(result.id);
        await ApplicationService().updateContractorTestAttempts(
          contractorId: widget.contractorId,
          testAttemptIds: updatedAttempts,
        );

        // Clear booked session since test is now complete
        await ApplicationService().updateContractorSession(
          contractorId: widget.contractorId,
          sessionId: null,
        );

        if (result.passed) {
          // Generate certificate and update status to passed
          await TestService().generateCertificate(
            contractorId: widget.contractorId,
            contractorName: profile.name,
            contractorIdNumber: profile.idNumber,
            certificationType: profile.certificationType.displayName,
            testScore: result.percentage.round(),
          );
          
          await ApplicationService().updateApplicationStatus(
            applicationId: widget.contractorId,
            status: ApplicationStatus.passed,
          );
        } else {
          // Update status to failed but eligible for rebook, and track the failed session
          await ApplicationService().updateApplicationStatus(
            applicationId: widget.contractorId,
            status: ApplicationStatus.failedEligibleForRebook,
          );
          
          // Track which session they failed in
          if (currentSessionId != null) {
            await ApplicationService().updateContractorFailedSession(
              contractorId: widget.contractorId,
              failedSessionId: currentSessionId,
            );
          }
        }
      }
    } catch (e) {
      setState(() => _isSubmitting = false);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to submit test: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Widget _buildQuestionNavigator() {
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Text(
            'Questions:',
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _questions.length,
              itemBuilder: (context, index) {
                final isAnswered = _selectedAnswers[index] != null;
                final isCurrent = index == _currentQuestionIndex;
                
                return GestureDetector(
                  onTap: () => _goToQuestion(index),
                  child: Container(
                    width: 40,
                    height: 40,
                    margin: const EdgeInsets.only(right: 8),
                    decoration: BoxDecoration(
                      color: isCurrent
                          ? Theme.of(context).primaryColor
                          : isAnswered
                              ? Colors.green
                              : Colors.grey[300],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: Text(
                        '${index + 1}',
                        style: TextStyle(
                          color: isCurrent || isAnswered ? Colors.white : Colors.black,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTestContent() {
    if (_questions.isEmpty) return const SizedBox.shrink();

    final question = _questions[_currentQuestionIndex];
    final selectedAnswer = _selectedAnswers[_currentQuestionIndex];

    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            question.category,
                            style: TextStyle(
                              color: Theme.of(context).primaryColor,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const Spacer(),
                        Text(
                          'Question ${_currentQuestionIndex + 1} of ${_questions.length}',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      question.question,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.builder(
                itemCount: question.options.length,
                itemBuilder: (context, index) {
                  final isSelected = selectedAnswer == index;
                  
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: InkWell(
                      onTap: () => _selectAnswer(index),
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected 
                                ? Theme.of(context).primaryColor
                                : Colors.transparent,
                            width: 2,
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 24,
                              height: 24,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: isSelected
                                    ? Theme.of(context).primaryColor
                                    : Colors.transparent,
                                border: Border.all(
                                  color: isSelected
                                      ? Theme.of(context).primaryColor
                                      : Colors.grey,
                                  width: 2,
                                ),
                              ),
                              child: isSelected
                                  ? const Icon(
                                      Icons.check,
                                      size: 16,
                                      color: Colors.white,
                                    )
                                  : null,
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Text(
                                question.options[index],
                                style: Theme.of(context).textTheme.bodyLarge,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavigationButtons() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            offset: const Offset(0, -2),
            blurRadius: 4,
          ),
        ],
      ),
      child: Row(
        children: [
          if (_currentQuestionIndex > 0) ...[
            OutlinedButton.icon(
              onPressed: _previousQuestion,
              icon: const Icon(Icons.arrow_back),
              label: const Text('Previous'),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Text(
              'Answered: ${_selectedAnswers.where((a) => a != null).length}/${_questions.length}',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
          ),
          if (_currentQuestionIndex < _questions.length - 1) ...[
            const SizedBox(width: 12),
            ElevatedButton.icon(
              onPressed: _nextQuestion,
              icon: const Icon(Icons.arrow_forward),
              label: const Text('Next'),
            ),
          ] else ...[
            const SizedBox(width: 12),
            ElevatedButton.icon(
              onPressed: _canSubmit ? _submitTest : null,
              icon: const Icon(Icons.send),
              label: const Text('Submit Test'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTestResults() {
    if (_testResult == null) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Icon(
            _testResult!.passed ? Icons.celebration : Icons.sentiment_dissatisfied,
            size: 80,
            color: _testResult!.passed ? Colors.green : Colors.red,
          ),
          const SizedBox(height: 24),
          Text(
            _testResult!.passed ? 'Congratulations!' : 'Test Not Passed',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: _testResult!.passed ? Colors.green : Colors.red,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Text(
                    'Your Score',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${_testResult!.score}/${_testResult!.totalQuestions}',
                    style: Theme.of(context).textTheme.displayMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: _testResult!.passed ? Colors.green : Colors.red,
                    ),
                  ),
                  Text(
                    '${_testResult!.percentage.toStringAsFixed(1)}%',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _testResult!.passed 
                        ? 'You have successfully passed the certification test! Your certificate will be available for download shortly.'
                        : 'You need ${TestService.passingScore}% to pass. You can book another test session from your dashboard to retake the exam.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
            ),
            child: const Text('Back to Dashboard'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Certification Test'),
        backgroundColor: Colors.transparent,
        automaticallyImplyLeading: !_testCompleted,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _isSubmitting
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 16),
                      Text('Submitting your test...'),
                    ],
                  ),
                )
              : _testCompleted
                  ? _buildTestResults()
                  : Column(
                      children: [
                        _buildQuestionNavigator(),
                        _buildTestContent(),
                        _buildNavigationButtons(),
                      ],
                    ),
    );
  }
}