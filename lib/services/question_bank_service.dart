import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:skillpath/models/test.dart';
import 'package:skillpath/services/api_client.dart';

class QuestionBankService {
  static const String _questionsKey = 'questions';
  static const String _testTemplatesKey = 'test_templates';

  static final QuestionBankService _instance = QuestionBankService._internal();
  factory QuestionBankService() => _instance;
  QuestionBankService._internal();

  List<TestQuestion> _questions = [];
  List<TestTemplate> _testTemplates = [];
  final ApiClient _api = ApiClient.instance();

  List<TestQuestion> get questions => List.unmodifiable(_questions);
  List<TestTemplate> get testTemplates => List.unmodifiable(_testTemplates);

  Future<void> initialize() async {
    await _loadQuestions();
    await _loadTestTemplates();
    await _ensureDefaultQuestions();
    await _syncQuestionsFromServer();
  }

  Future<void> _loadQuestions() async {
    final prefs = await SharedPreferences.getInstance();
    final questionsData = prefs.getString(_questionsKey);
    if (questionsData != null) {
      final questionsList = (json.decode(questionsData) as List)
          .map((q) => TestQuestion.fromMap(q))
          .toList();
      _questions = questionsList;
    }
  }

  Future<void> _loadTestTemplates() async {
    final prefs = await SharedPreferences.getInstance();
    final templatesData = prefs.getString(_testTemplatesKey);
    if (templatesData != null) {
      final templatesList = (json.decode(templatesData) as List)
          .map((t) => TestTemplate.fromMap(t))
          .toList();
      _testTemplates = templatesList;
    }
  }

  Future<void> _saveQuestions() async {
    final prefs = await SharedPreferences.getInstance();
    final questionsJson = _questions.map((q) => q.toMap()).toList();
    await prefs.setString(_questionsKey, json.encode(questionsJson));
  }

  Future<void> _saveTestTemplates() async {
    final prefs = await SharedPreferences.getInstance();
    final templatesJson = _testTemplates.map((t) => t.toMap()).toList();
    await prefs.setString(_testTemplatesKey, json.encode(templatesJson));
  }

  Future<void> _ensureDefaultQuestions() async {
    // Clear all existing questions to ensure we only have the default safety questions
    _questions.clear();
    bool needsUpdate = true;
    
    final defaultQuestions = [
      TestQuestion(
        id: 'safety_q1',
        question: 'What is the minimum safety distance from overhead power lines when using equipment?',
        options: ['5 feet', '10 feet', '15 feet', '20 feet'],
        correctAnswerIndex: 1,
        category: 'Electrical Safety',
        type: QuestionType.multipleChoice,
        explanation: 'OSHA requires maintaining at least 10 feet clearance from overhead power lines.',
        difficultyLevel: 2,
        createdBy: 'system',
        createdAt: DateTime.now(),
      ),
      TestQuestion(
        id: 'safety_q2',
        question: 'Personal protective equipment (PPE) must be inspected before each use.',
        correctAnswer: 'true',
        category: 'Safety Equipment',
        type: QuestionType.trueFalse,
        explanation: 'Regular inspection of PPE is essential to ensure it provides adequate protection.',
        difficultyLevel: 1,
        createdBy: 'system',
        createdAt: DateTime.now(),
      ),
      TestQuestion(
        id: 'safety_q3',
        question: 'What should you do if you discover damaged safety equipment?',
        correctAnswer: 'Remove it from service immediately',
        category: 'Safety Procedures',
        type: QuestionType.fillInTheBlank,
        explanation: 'Damaged safety equipment must be removed from service to prevent injury.',
        difficultyLevel: 1,
        createdBy: 'system',
        createdAt: DateTime.now(),
      ),
      TestQuestion(
        id: 'safety_q4',
        question: 'Which class of fire extinguisher is used for electrical fires?',
        options: ['Class A', 'Class B', 'Class C', 'Class D'],
        correctAnswerIndex: 2,
        category: 'Fire Safety',
        type: QuestionType.multipleChoice,
        explanation: 'Class C extinguishers are specifically designed for electrical fires.',
        difficultyLevel: 2,
        createdBy: 'system',
        createdAt: DateTime.now(),
      ),
      TestQuestion(
        id: 'safety_q5',
        question: 'Fall protection is required when working at heights above 6 feet.',
        correctAnswer: 'true',
        category: 'Fall Protection',
        type: QuestionType.trueFalse,
        explanation: 'OSHA requires fall protection systems when working at heights of 6 feet or more.',
        difficultyLevel: 1,
        createdBy: 'system',
        createdAt: DateTime.now(),
      ),
      TestQuestion(
        id: 'safety_q6',
        question: 'What is the maximum weight limit for manual lifting without mechanical assistance?',
        correctAnswer: '50 pounds',
        category: 'Manual Handling',
        type: QuestionType.fillInTheBlank,
        explanation: 'NIOSH recommends a 50-pound limit for manual lifting to prevent back injuries.',
        difficultyLevel: 2,
        createdBy: 'system',
        createdAt: DateTime.now(),
      ),
      TestQuestion(
        id: 'safety_q7',
        question: 'Which of the following is the correct procedure for lockout/tagout?',
        options: ['Turn off equipment only', 'Lock and tag the energy source', 'Just remove the fuse', 'Turn off main breaker'],
        correctAnswerIndex: 1,
        category: 'Equipment Safety',
        type: QuestionType.multipleChoice,
        explanation: 'Proper lockout/tagout requires both locking and tagging energy isolation devices.',
        difficultyLevel: 2,
        createdBy: 'system',
        createdAt: DateTime.now(),
      ),
      TestQuestion(
        id: 'safety_q8',
        question: 'Safety meetings should be conducted monthly for all workers.',
        correctAnswer: 'false',
        category: 'Safety Training',
        type: QuestionType.trueFalse,
        explanation: 'Safety meetings should be conducted more frequently, typically weekly or bi-weekly.',
        difficultyLevel: 1,
        createdBy: 'system',
        createdAt: DateTime.now(),
      ),
      TestQuestion(
        id: 'safety_q9',
        question: 'What is the first step in responding to a workplace accident?',
        correctAnswer: 'Ensure the area is safe',
        category: 'Emergency Response',
        type: QuestionType.fillInTheBlank,
        explanation: 'Safety of responders and other workers must be ensured before providing aid.',
        difficultyLevel: 2,
        createdBy: 'system',
        createdAt: DateTime.now(),
      ),
      TestQuestion(
        id: 'safety_q10',
        question: 'Which document provides detailed safety information about hazardous chemicals?',
        options: ['Safety Data Sheet (SDS)', 'Material Safety Data Sheet (MSDS)', 'Both A and B', 'Neither A nor B'],
        correctAnswerIndex: 2,
        category: 'Hazardous Materials',
        type: QuestionType.multipleChoice,
        explanation: 'Both SDS (current) and MSDS (previous term) refer to documents containing chemical safety information.',
        difficultyLevel: 2,
        createdBy: 'system',
        createdAt: DateTime.now(),
      ),
      TestQuestion(
        id: 'office_safety_q1',
        question: 'Which of the following is the BEST way to prevent slips, trips, and falls in the office?',
        options: ['Wearing sunglasses indoors', 'Keeping walkways free of clutter and spills', 'Leaving boxes in hallways for convenience', 'Walking quickly through the office'],
        correctAnswerIndex: 1,
        category: 'Office Safety',
        type: QuestionType.multipleChoice,
        explanation: 'Keeping walkways free of clutter and spills is essential for preventing workplace accidents.',
        difficultyLevel: 1,
        createdBy: 'system',
        createdAt: DateTime.now(),
      ),
      TestQuestion(
        id: 'office_safety_q2',
        question: 'When working at a computer for long periods, which practice helps reduce eye strain and discomfort?',
        options: ['Looking at the screen without breaks', 'Using very dim lighting', 'Following the 20-20-20 rule (every 20 minutes, look 20 feet away for 20 seconds)', 'Sitting as close to the monitor as possible'],
        correctAnswerIndex: 2,
        category: 'Office Safety',
        type: QuestionType.multipleChoice,
        explanation: 'The 20-20-20 rule is a proven method to reduce eye strain from prolonged computer use.',
        difficultyLevel: 1,
        createdBy: 'system',
        createdAt: DateTime.now(),
      ),
      TestQuestion(
        id: 'office_safety_q3',
        question: 'What should you do FIRST if you discover an electrical cord in the office is frayed or damaged?',
        options: ['Use tape to cover the damaged part', 'Continue using it until it completely fails', 'Report it immediately and stop using it', 'Tuck it under the carpet to prevent tripping'],
        correctAnswerIndex: 2,
        category: 'Office Safety',
        type: QuestionType.multipleChoice,
        explanation: 'Damaged electrical equipment must be reported immediately and removed from use to prevent electrical hazards.',
        difficultyLevel: 1,
        createdBy: 'system',
        createdAt: DateTime.now(),
      ),
    ];

    // Add all default safety questions (clearing any others)
    for (final question in defaultQuestions) {
      await addQuestion(question);
    }
    
    // Only create templates if none exist or if we added new questions
    if (_testTemplates.isEmpty || needsUpdate) {
      // Create multiple default test templates
      final templates = [
        TestTemplate(
          id: 'template_basic_safety',
          name: 'Basic Safety Assessment',
          description: 'A comprehensive safety assessment covering basic construction safety principles.',
          questionIds: defaultQuestions.take(5).map((q) => q.id).toList(), // First 5 questions
          duration: 30,
          passingScore: 80,
          category: 'Safety',
          createdBy: 'system',
          createdAt: DateTime.now(),
        ),
        TestTemplate(
          id: 'template_solar_designer',
          name: 'Solar Power Designer Certification',
          description: 'Certification exam for solar power system design and planning.',
          questionIds: defaultQuestions.where((q) => ['Safety Equipment', 'Regulations', 'Electrical Safety', 'Fire Safety'].contains(q.category)).map((q) => q.id).toList(),
          duration: 45,
          passingScore: 85,
          category: 'Solar Design',
          createdBy: 'system',
          createdAt: DateTime.now(),
        ),
        TestTemplate(
          id: 'template_solar_installer',
          name: 'Solar Power Installer Certification',
          description: 'Certification exam for solar panel installation and maintenance.',
          questionIds: defaultQuestions.map((q) => q.id).toList(), // All questions
          duration: 50,
          passingScore: 75,
          category: 'Solar Installation',
          createdBy: 'system',
          createdAt: DateTime.now(),
        ),
        TestTemplate(
          id: 'template_office_safety',
          name: 'Office Safety Certification',
          description: 'Certification exam covering basic office safety principles and procedures.',
          questionIds: defaultQuestions.where((q) => q.category == 'Office Safety').map((q) => q.id).toList(),
          duration: 20,
          passingScore: 70,
          category: 'Office Safety',
          createdBy: 'system',
          createdAt: DateTime.now(),
        ),
      ];

      // Clear existing templates if we're updating
      if (needsUpdate) {
        _testTemplates.clear();
      }
      
      for (final template in templates) {
        await addTestTemplate(template);
      }
    }
  }

  Future<void> _syncQuestionsFromServer() async {
    try {
      final response = await _api.get('/questions');
      final payload = response is Map<String, dynamic>
          ? (response['data'] as List<dynamic>?) ?? []
          : response as List<dynamic>;

      if (payload.isEmpty) return;

      final serverQuestions = payload
          .map((question) {
            if (question is! Map) return null;
            final questionMap = Map<String, dynamic>.from(question);
            if (questionMap.isEmpty) return null;
            return TestQuestion.fromMap(questionMap);
          })
          .whereType<TestQuestion>()
          .toList();

      if (serverQuestions.isNotEmpty) {
        _questions = serverQuestions;
        await _saveQuestions();
      }
    } catch (error) {
      print('Question sync failed: $error');
    }
  }

  // Question management
  Future<void> addQuestion(TestQuestion question) async {
    _questions.add(question);
    await _saveQuestions();
  }

  Future<void> updateQuestion(TestQuestion updatedQuestion) async {
    final index = _questions.indexWhere((q) => q.id == updatedQuestion.id);
    if (index != -1) {
      _questions[index] = updatedQuestion;
      await _saveQuestions();
    }
  }

  Future<void> deleteQuestion(String questionId) async {
    _questions.removeWhere((q) => q.id == questionId);
    // Also remove from any test templates
    for (int i = 0; i < _testTemplates.length; i++) {
      if (_testTemplates[i].questionIds.contains(questionId)) {
        final updatedTemplate = _testTemplates[i].copyWith(
          questionIds: _testTemplates[i].questionIds.where((id) => id != questionId).toList(),
        );
        _testTemplates[i] = updatedTemplate;
      }
    }
    await _saveQuestions();
    await _saveTestTemplates();
  }

  // Test template management
  Future<void> addTestTemplate(TestTemplate template) async {
    _testTemplates.add(template);
    await _saveTestTemplates();
  }

  Future<void> updateTestTemplate(TestTemplate updatedTemplate) async {
    final index = _testTemplates.indexWhere((t) => t.id == updatedTemplate.id);
    if (index != -1) {
      _testTemplates[index] = updatedTemplate;
      await _saveTestTemplates();
    }
  }

  Future<void> deleteTestTemplate(String templateId) async {
    _testTemplates.removeWhere((t) => t.id == templateId);
    await _saveTestTemplates();
  }

  // Filtering and searching
  List<TestQuestion> getQuestionsByCategory(String category) =>
      _questions.where((q) => q.category.toLowerCase() == category.toLowerCase()).toList();

  List<TestQuestion> getQuestionsByType(QuestionType type) =>
      _questions.where((q) => q.type == type).toList();

  List<TestQuestion> getQuestionsByDifficulty(int difficulty) =>
      _questions.where((q) => q.difficultyLevel == difficulty).toList();

  List<TestQuestion> searchQuestions(String query) =>
      _questions.where((q) => 
        q.question.toLowerCase().contains(query.toLowerCase()) ||
        q.category.toLowerCase().contains(query.toLowerCase())
      ).toList();

  List<String> getUniqueCategories() =>
      _questions.map((q) => q.category).toSet().toList()..sort();

  TestQuestion? getQuestionById(String id) =>
      _questions.where((q) => q.id == id).firstOrNull;

  TestTemplate? getTestTemplateById(String id) =>
      _testTemplates.where((t) => t.id == id).firstOrNull;

  List<TestQuestion> getQuestionsByIds(List<String> ids) =>
      _questions.where((q) => ids.contains(q.id)).toList();
}
