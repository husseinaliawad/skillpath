import 'dart:convert';
import 'dart:math';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:skillpath/models/test.dart';
import 'package:skillpath/services/api_client.dart';
import 'package:skillpath/services/question_bank_service.dart';

class TestService {
  static const String _questionsKey = 'questions';
  static const String _resultsKey = 'testResults';
  static const String _certificatesKey = 'certificates';
  static const String _testSessionsKey = 'testSessions';
  static const String _testTemplatesKey = 'testTemplates';
  static const int passingScore = 70;

  static final TestService _instance = TestService._internal();
  factory TestService() => _instance;
  TestService._internal();
  final ApiClient _api = ApiClient.instance();
  final List<TestTemplate> _testTemplates = [];

  Future<void> initialize() async {
    await _ensureDefaultQuestions();
    await _syncTestTemplatesFromServer();
  }

  Future<void> _ensureDefaultQuestions() async {
    final prefs = await SharedPreferences.getInstance();
    final questionsData = prefs.getString(_questionsKey);
    
    // Clear old questions to migrate to new format - this will only happen once
    if (questionsData != null) {
      try {
        final existingQuestions = (json.decode(questionsData) as List)
            .map((q) => TestQuestion.fromMap(q))
            .toList();
        
        // Check if questions are in old format (missing required fields)
        if (existingQuestions.isNotEmpty && existingQuestions.first.createdBy.isEmpty) {
          await prefs.remove(_questionsKey);
        } else if (existingQuestions.isNotEmpty) {
          // Questions are in new format, don't recreate
          return;
        }
      } catch (e) {
        // Error parsing, clear and recreate
        await prefs.remove(_questionsKey);
      }
    }
    
    // Create new format questions
    final defaultQuestions = [
      TestQuestion(
        id: 'q1',
        question: 'What is the most important safety practice when working with electrical equipment?',
        options: [
          'Working quickly to finish faster',
          'Always turn off power and use lockout/tagout procedures',
          'Using metal tools for better conductivity',
          'Working alone for better concentration'
        ],
        correctAnswerIndex: 1,
        category: 'Safety',
        type: QuestionType.multipleChoice,
        createdBy: 'system',
        createdAt: DateTime.now(),
      ),
      TestQuestion(
        id: 'q2',
        question: 'How often should safety equipment be inspected?',
        options: [
          'Once a year',
          'Only when it looks damaged',
          'Before each use',
          'Never, if it\'s new'
        ],
        correctAnswerIndex: 2,
        category: 'Safety',
        type: QuestionType.multipleChoice,
        createdBy: 'system',
        createdAt: DateTime.now(),
      ),
      TestQuestion(
        id: 'q3',
        question: 'What should you do if you notice a safety hazard at the worksite?',
        options: [
          'Ignore it if it doesn\'t affect your work',
          'Report it immediately to the supervisor',
          'Fix it yourself without telling anyone',
          'Work around it carefully'
        ],
        correctAnswerIndex: 1,
        category: 'Safety',
        type: QuestionType.multipleChoice,
        createdBy: 'system',
        createdAt: DateTime.now(),
      ),
      TestQuestion(
        id: 'q4',
        question: 'Which of the following is required personal protective equipment (PPE) for most construction sites?',
        options: [
          'Sunglasses only',
          'Hard hat, safety glasses, and steel-toed boots',
          'Casual clothing',
          'Only gloves'
        ],
        correctAnswerIndex: 1,
        category: 'Equipment',
        type: QuestionType.multipleChoice,
        createdBy: 'system',
        createdAt: DateTime.now(),
      ),
      TestQuestion(
        id: 'q5',
        question: 'What is the proper procedure for lifting heavy objects?',
        options: [
          'Bend your back and lift with your arms',
          'Lift as quickly as possible',
          'Bend your knees, keep your back straight, and lift with your legs',
          'Always lift alone to avoid coordination issues'
        ],
        correctAnswerIndex: 2,
        category: 'Safety',
        type: QuestionType.multipleChoice,
        createdBy: 'system',
        createdAt: DateTime.now(),
      ),
      TestQuestion(
        id: 'q6',
        question: 'When working at heights, what is the minimum requirement for fall protection?',
        options: [
          'No protection needed if you\'re careful',
          '6 feet and above',
          '10 feet and above',
          '20 feet and above'
        ],
        correctAnswerIndex: 1,
        category: 'Safety',
        type: QuestionType.multipleChoice,
        createdBy: 'system',
        createdAt: DateTime.now(),
      ),
      TestQuestion(
        id: 'q7',
        question: 'What should you do before operating any power tool?',
        options: [
          'Start using it immediately',
          'Check that it\'s properly maintained and read safety instructions',
          'Only check if it looks broken',
          'Ask someone else to test it first'
        ],
        correctAnswerIndex: 1,
        category: 'Equipment',
        type: QuestionType.multipleChoice,
        createdBy: 'system',
        createdAt: DateTime.now(),
      ),
      TestQuestion(
        id: 'q8',
        question: 'In case of an emergency at the worksite, what should be your first priority?',
        options: [
          'Finish your current task',
          'Take photos for documentation',
          'Ensure personal safety and call for help',
          'Try to fix the problem yourself'
        ],
        correctAnswerIndex: 2,
        category: 'Emergency',
        type: QuestionType.multipleChoice,
        createdBy: 'system',
        createdAt: DateTime.now(),
      ),
      TestQuestion(
        id: 'q9',
        question: 'What does OSHA stand for?',
        options: [
          'Occupational Safety and Health Administration',
          'Office of Safety and Health Affairs',
          'Organization for Safety and Health Awareness',
          'Official Safety and Health Authority'
        ],
        correctAnswerIndex: 0,
        category: 'Regulations',
        type: QuestionType.multipleChoice,
        createdBy: 'system',
        createdAt: DateTime.now(),
      ),
      TestQuestion(
        id: 'q10',
        question: 'How should chemicals and hazardous materials be stored?',
        options: [
          'Anywhere convenient',
          'In direct sunlight for visibility',
          'According to manufacturer guidelines and safety data sheets',
          'Mixed together to save space'
        ],
        correctAnswerIndex: 2,
        category: 'Safety',
        type: QuestionType.multipleChoice,
        createdBy: 'system',
        createdAt: DateTime.now(),
      ),
    ];
    
    final questionsJson = defaultQuestions.map((q) => q.toMap()).toList();
    await prefs.setString(_questionsKey, json.encode(questionsJson));
  }

  Future<void> _syncTestTemplatesFromServer() async {
    try {
      final response = await _api.get('/tests');
      final payload = response is Map<String, dynamic>
          ? (response['data'] as List<dynamic>?) ?? []
          : response as List<dynamic>;
      if (payload.isEmpty) return;

      final refreshedTemplates = <TestTemplate>[];
      for (final item in payload) {
        if (item is! Map<String, dynamic>) continue;
        final metadata = item['metadata'] is Map ? Map<String, dynamic>.from(item['metadata']) : {};
        final questionIds = (metadata['question_ids'] ?? metadata['questions'] ?? []) is List
            ? List<String>.from(metadata['question_ids'] ?? metadata['questions'])
            : <String>[];
        refreshedTemplates.add(TestTemplate(
          id: item['id']?.toString() ?? '',
          name: item['title'] ?? 'Untitled Test',
          description: item['description'] ?? '',
          questionIds: questionIds,
          duration: item['duration_minutes'] ?? item['duration'] ?? 60,
          passingScore: metadata['passing_score'] ?? metadata['passingScore'] ?? passingScore,
          category: metadata['category'] ?? item['category'] ?? 'General',
          createdBy: item['assigned_by']?.toString() ??
              metadata['created_by'] ??
              'system',
          createdAt: DateTime.parse(item['created_at'] ??
              item['createdAt'] ??
              DateTime.now().toIso8601String()),
          updatedAt: item['updated_at'] != null
              ? DateTime.parse(item['updated_at'])
              : item['updatedAt'] != null
                  ? DateTime.parse(item['updatedAt'])
                  : null,
        ));
      }

      if (refreshedTemplates.isNotEmpty) {
        _testTemplates.clear();
        _testTemplates.addAll(refreshedTemplates);
        await _saveTestTemplates();
      }
    } catch (error) {
      print('Failed to sync test templates: $error');
    }
  }
  
  Future<void> _saveTestTemplates() async {
    final prefs = await SharedPreferences.getInstance();
    final templatesJson = _testTemplates.map((t) => t.toMap()).toList();
    await prefs.setString(_testTemplatesKey, json.encode(templatesJson));
  }

  Future<List<TestQuestion>> getAllQuestions() async {
    final prefs = await SharedPreferences.getInstance();
    final questionsData = prefs.getString(_questionsKey) ?? '[]';
    return (json.decode(questionsData) as List)
        .map((q) => TestQuestion.fromMap(q))
        .toList();
  }

  Future<List<TestQuestion>> getRandomQuestions({int count = 10}) async {
    final allQuestions = await getAllQuestions();
    allQuestions.shuffle(Random());
    return allQuestions.take(count).toList();
  }

  /// Get questions from a specific test template
  Future<List<TestQuestion>> getQuestionsFromTemplate(String templateId) async {
    final questionBank = QuestionBankService();
    final template = questionBank.testTemplates.where((t) => t.id == templateId).firstOrNull;
    
    if (template == null) {
      throw Exception('Test template not found: $templateId');
    }
    
    final allQuestions = await getAllQuestions();
    final templateQuestions = allQuestions
        .where((q) => template.questionIds.contains(q.id))
        .toList();
    
    if (templateQuestions.isEmpty) {
      throw Exception('No questions found for template: ${template.name}');
    }
    
    return templateQuestions;
  }

  Future<TestResult> submitTest({
    required String contractorId,
    required List<TestQuestion> questions,
    required List<int> selectedAnswers,
    String? sessionId,
  }) async {
    int score = 0;
    for (int i = 0; i < questions.length; i++) {
      if (i < selectedAnswers.length) {
        final question = questions[i];
        final selectedAnswer = selectedAnswers[i];
        
        // Handle different question types
        if (question.type == QuestionType.multipleChoice) {
          if (selectedAnswer == question.correctAnswerIndex) {
            score++;
          }
        } else if (question.type == QuestionType.trueFalse) {
          // For true/false, 0 = false, 1 = true
          final selectedBool = selectedAnswer == 1;
          final correctBool = question.correctAnswer?.toLowerCase() == 'true';
          if (selectedBool == correctBool) {
            score++;
          }
        }
        // Note: Fill-in-the-blank and essay questions need different handling
        // For now, we'll only auto-score multiple choice and true/false
      }
    }

    final percentage = (score / questions.length) * 100;
    final passed = percentage >= passingScore;

    final result = TestResult(
      id: 'result_${DateTime.now().millisecondsSinceEpoch}',
      contractorId: contractorId,
      questionIds: questions.map((q) => q.id).toList(),
      selectedAnswers: selectedAnswers,
      score: score,
      totalQuestions: questions.length,
      completedAt: DateTime.now(),
      passed: passed,
      sessionId: sessionId,
    );

    await _saveTestResult(result);
    return result;
  }

  Future<void> _saveTestResult(TestResult result) async {
    final prefs = await SharedPreferences.getInstance();
    final resultsData = prefs.getString(_resultsKey) ?? '[]';
    final results = (json.decode(resultsData) as List)
        .map((r) => TestResult.fromMap(r))
        .toList();
    
    results.add(result);
    final resultsJson = results.map((r) => r.toMap()).toList();
    await prefs.setString(_resultsKey, json.encode(resultsJson));
  }

  Future<TestResult?> getTestResult(String contractorId) async {
    final prefs = await SharedPreferences.getInstance();
    final resultsData = prefs.getString(_resultsKey) ?? '[]';
    final results = (json.decode(resultsData) as List)
        .map((r) => TestResult.fromMap(r))
        .toList();
    
    return results.where((r) => r.contractorId == contractorId).firstOrNull;
  }

  Future<Certificate> generateCertificate({
    required String contractorId,
    required String contractorName,
    required String contractorIdNumber,
    required String certificationType,
    required int testScore,
  }) async {
    final certificate = Certificate(
      id: 'cert_${DateTime.now().millisecondsSinceEpoch}',
      contractorId: contractorId,
      contractorName: contractorName,
      contractorIdNumber: contractorIdNumber,
      certificationType: certificationType,
      testScore: testScore,
      passDate: DateTime.now(),
      certificateNumber: 'SP-${DateTime.now().year}-${contractorIdNumber}',
    );

    await _saveCertificate(certificate);
    return certificate;
  }

  Future<void> _saveCertificate(Certificate certificate) async {
    final prefs = await SharedPreferences.getInstance();
    final certificatesData = prefs.getString(_certificatesKey) ?? '[]';
    final certificates = (json.decode(certificatesData) as List)
        .map((c) => Certificate.fromMap(c))
        .toList();
    
    certificates.add(certificate);
    final certificatesJson = certificates.map((c) => c.toMap()).toList();
    await prefs.setString(_certificatesKey, json.encode(certificatesJson));
  }

  Future<Certificate?> getCertificate(String contractorId) async {
    final prefs = await SharedPreferences.getInstance();
    final certificatesData = prefs.getString(_certificatesKey) ?? '[]';
    final certificates = (json.decode(certificatesData) as List)
        .map((c) => Certificate.fromMap(c))
        .toList();
    
    return certificates.where((c) => c.contractorId == contractorId).firstOrNull;
  }

  // Test Session Management
  Future<TestSession> createTestSession({
    required DateTime dateTime,
    required int maxAttendees,
    required String trainerId,
    String? testTemplateId,
  }) async {
    final now = DateTime.now();
    final session = TestSession(
      id: 'session_${now.millisecondsSinceEpoch}',
      dateTime: dateTime,
      maxAttendees: maxAttendees,
      bookedContractors: [],
      createdByTrainerId: trainerId,
      createdAt: now,
      testTemplateId: testTemplateId,
    );

    await _saveTestSession(session);
    return session;
  }

  Future<void> _saveTestSession(TestSession session) async {
    final prefs = await SharedPreferences.getInstance();
    final sessionsData = prefs.getString(_testSessionsKey) ?? '[]';
    final sessions = (json.decode(sessionsData) as List)
        .map((s) => TestSession.fromMap(s))
        .toList();
    
    sessions.add(session);
    final sessionsJson = sessions.map((s) => s.toMap()).toList();
    await prefs.setString(_testSessionsKey, json.encode(sessionsJson));
  }

  Future<List<TestSession>> getAllTestSessions() async {
    final prefs = await SharedPreferences.getInstance();
    final sessionsData = prefs.getString(_testSessionsKey) ?? '[]';
    final sessions = (json.decode(sessionsData) as List)
        .map((s) => TestSession.fromMap(s))
        .toList();
    
    // Sort by date/time
    sessions.sort((a, b) => a.dateTime.compareTo(b.dateTime));
    return sessions;
  }

  Future<List<TestSession>> getAvailableTestSessions() async {
    final allSessions = await getAllTestSessions();
    final now = DateTime.now();
    
    return allSessions.where((session) {
      return session.dateTime.isAfter(now) && !session.isFull;
    }).toList();
  }

  Future<TestSession?> getContractorBookedSession(String contractorId) async {
    final allSessions = await getAllTestSessions();
    return allSessions.where((session) => session.isBookedBy(contractorId)).firstOrNull;
  }

  Future<bool> bookTestSession({
    required String sessionId,
    required String contractorId,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final sessionsData = prefs.getString(_testSessionsKey) ?? '[]';
    final sessions = (json.decode(sessionsData) as List)
        .map((s) => TestSession.fromMap(s))
        .toList();
    
    // Check if contractor already has a booking
    final hasExistingBooking = sessions.any((s) => s.isBookedBy(contractorId));
    if (hasExistingBooking) {
      return false; // Contractor already has a booking
    }
    
    final sessionIndex = sessions.indexWhere((s) => s.id == sessionId);
    if (sessionIndex == -1) return false;
    
    final session = sessions[sessionIndex];
    if (session.isFull) {
      return false;
    }
    
    // Create updated session with the contractor added
    final updatedSession = TestSession(
      id: session.id,
      dateTime: session.dateTime,
      maxAttendees: session.maxAttendees,
      bookedContractors: [...session.bookedContractors, contractorId],
      createdByTrainerId: session.createdByTrainerId,
      createdAt: session.createdAt,
      testTemplateId: session.testTemplateId, // Preserve the template ID
    );
    
    sessions[sessionIndex] = updatedSession;
    final sessionsJson = sessions.map((s) => s.toMap()).toList();
    await prefs.setString(_testSessionsKey, json.encode(sessionsJson));
    
    return true;
  }

  Future<List<TestResult>> getContractorTestResults(String contractorId) async {
    final prefs = await SharedPreferences.getInstance();
    final resultsData = prefs.getString(_resultsKey) ?? '[]';
    final allResults = (json.decode(resultsData) as List)
        .map((r) => TestResult.fromMap(r))
        .toList();
    
    return allResults.where((result) => result.contractorId == contractorId).toList()
      ..sort((a, b) => b.completedAt.compareTo(a.completedAt)); // Most recent first
  }
}
