enum QuestionType { multipleChoice, fillInTheBlank, trueFalse, essay }

class TestQuestion {
  final String id;
  final String question;
  final List<String> options; // For multiple choice
  final int correctAnswerIndex; // For multiple choice
  final String? correctAnswer; // For fill in the blank or true/false
  final String category;
  final QuestionType type;
  final String? explanation; // Optional explanation for the answer
  final int difficultyLevel; // 1-5 difficulty rating
  final String createdBy; // Exam creator who created this question
  final DateTime createdAt;
  final DateTime? updatedAt;

  TestQuestion({
    required this.id,
    required this.question,
    this.options = const [],
    this.correctAnswerIndex = -1,
    this.correctAnswer,
    required this.category,
    required this.type,
    this.explanation,
    this.difficultyLevel = 1,
    required this.createdBy,
    required this.createdAt,
    this.updatedAt,
  });

  TestQuestion copyWith({
    String? question,
    List<String>? options,
    int? correctAnswerIndex,
    String? correctAnswer,
    String? category,
    QuestionType? type,
    String? explanation,
    int? difficultyLevel,
    DateTime? updatedAt,
  }) => TestQuestion(
    id: id,
    question: question ?? this.question,
    options: options ?? this.options,
    correctAnswerIndex: correctAnswerIndex ?? this.correctAnswerIndex,
    correctAnswer: correctAnswer ?? this.correctAnswer,
    category: category ?? this.category,
    type: type ?? this.type,
    explanation: explanation ?? this.explanation,
    difficultyLevel: difficultyLevel ?? this.difficultyLevel,
    createdBy: createdBy,
    createdAt: createdAt,
    updatedAt: updatedAt ?? DateTime.now(),
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'question': question,
    'question_text': question,
    'options': options,
    'correctAnswerIndex': correctAnswerIndex,
    'correctAnswer': correctAnswer,
    'category': category,
    'type': type.name,
    'explanation': explanation,
    'difficultyLevel': difficultyLevel,
    'difficulty_level': difficultyLevel,
    'createdBy': createdBy,
    'created_by': createdBy,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt?.toIso8601String(),
  };

  factory TestQuestion.fromMap(Map<String, dynamic> map) {
    final questionText = map['question'] ??
        map['question_text'] ??
        map['text'] ??
        '';
    final typeString = map['type'] ?? map['question_type'] ?? 'multipleChoice';
    final createdAtValue = map['createdAt'] ?? map['created_at'];
    final updatedAtValue = map['updatedAt'] ?? map['updated_at'];

    return TestQuestion(
      id: map['id'] ?? '',
      question: questionText,
      options: (map['options'] ?? map['choices'] ?? []) is List
          ? List<String>.from(map['options'] ?? map['choices'] ?? [])
          : [],
      correctAnswerIndex: map['correctAnswerIndex'] ??
          map['correct_answer_index'] ??
          -1,
      correctAnswer: map['correctAnswer'] ?? map['correct_answer'],
      category: map['category'] ?? map['subject'] ?? '',
      type: QuestionType.values.firstWhere(
        (t) => t.name == typeString,
        orElse: () => QuestionType.multipleChoice,
      ),
      explanation: map['explanation'],
      difficultyLevel: map['difficultyLevel'] ??
          map['difficulty_level'] ??
          map['level'] ??
          1,
      createdBy: map['createdBy'] ?? map['created_by'] ?? '',
      createdAt: createdAtValue != null
          ? DateTime.parse(createdAtValue)
          : DateTime.now(),
      updatedAt: updatedAtValue != null
          ? DateTime.parse(updatedAtValue)
          : null,
    );
  }
}

class TestResult {
  final String id;
  final String contractorId;
  final List<String> questionIds;
  final List<int> selectedAnswers;
  final int score;
  final int totalQuestions;
  final DateTime completedAt;
  final bool passed;
  final String? sessionId; // Track which session this test was taken in

  TestResult({
    required this.id,
    required this.contractorId,
    required this.questionIds,
    required this.selectedAnswers,
    required this.score,
    required this.totalQuestions,
    required this.completedAt,
    required this.passed,
    this.sessionId,
  });

  double get percentage => (score / totalQuestions) * 100;

  Map<String, dynamic> toMap() => {
    'id': id,
    'contractorId': contractorId,
    'questionIds': questionIds,
    'selectedAnswers': selectedAnswers,
    'score': score,
    'totalQuestions': totalQuestions,
    'completedAt': completedAt.toIso8601String(),
    'passed': passed,
    'sessionId': sessionId,
  };

  factory TestResult.fromMap(Map<String, dynamic> map) => TestResult(
    id: map['id'] ?? '',
    contractorId: map['contractorId'] ?? '',
    questionIds: List<String>.from(map['questionIds'] ?? []),
    selectedAnswers: List<int>.from(map['selectedAnswers'] ?? []),
    score: map['score'] ?? 0,
    totalQuestions: map['totalQuestions'] ?? 0,
    completedAt: DateTime.parse(map['completedAt']),
    passed: map['passed'] ?? false,
    sessionId: map['sessionId'],
  );
}

class Certificate {
  final String id;
  final String contractorId;
  final String contractorName;
  final String contractorIdNumber;
  final String certificationType;
  final int testScore;
  final DateTime passDate;
  final String certificateNumber;

  Certificate({
    required this.id,
    required this.contractorId,
    required this.contractorName,
    required this.contractorIdNumber,
    required this.certificationType,
    required this.testScore,
    required this.passDate,
    required this.certificateNumber,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'contractorId': contractorId,
    'contractorName': contractorName,
    'contractorIdNumber': contractorIdNumber,
    'certificationType': certificationType,
    'testScore': testScore,
    'passDate': passDate.toIso8601String(),
    'certificateNumber': certificateNumber,
  };

  factory Certificate.fromMap(Map<String, dynamic> map) => Certificate(
    id: map['id'] ?? '',
    contractorId: map['contractorId'] ?? '',
    contractorName: map['contractorName'] ?? '',
    contractorIdNumber: map['contractorIdNumber'] ?? '',
    certificationType: map['certificationType'] ?? '',
    testScore: map['testScore'] ?? 0,
    passDate: DateTime.parse(map['passDate']),
    certificateNumber: map['certificateNumber'] ?? '',
  );
}

class TestTemplate {
  final String id;
  final String name;
  final String description;
  final List<String> questionIds;
  final int duration; // in minutes
  final int passingScore; // minimum score to pass (percentage)
  final String category;
  final bool isActive;
  final String createdBy; // Exam creator who created this template
  final DateTime createdAt;
  final DateTime? updatedAt;

  TestTemplate({
    required this.id,
    required this.name,
    required this.description,
    required this.questionIds,
    required this.duration,
    required this.passingScore,
    required this.category,
    this.isActive = true,
    required this.createdBy,
    required this.createdAt,
    this.updatedAt,
  });

  TestTemplate copyWith({
    String? name,
    String? description,
    List<String>? questionIds,
    int? duration,
    int? passingScore,
    String? category,
    bool? isActive,
    DateTime? updatedAt,
  }) => TestTemplate(
    id: id,
    name: name ?? this.name,
    description: description ?? this.description,
    questionIds: questionIds ?? this.questionIds,
    duration: duration ?? this.duration,
    passingScore: passingScore ?? this.passingScore,
    category: category ?? this.category,
    isActive: isActive ?? this.isActive,
    createdBy: createdBy,
    createdAt: createdAt,
    updatedAt: updatedAt ?? DateTime.now(),
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'description': description,
    'questionIds': questionIds,
    'duration': duration,
    'passingScore': passingScore,
    'category': category,
    'isActive': isActive,
    'createdBy': createdBy,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt?.toIso8601String(),
  };

  factory TestTemplate.fromMap(Map<String, dynamic> map) => TestTemplate(
    id: map['id'] ?? '',
    name: map['name'] ?? '',
    description: map['description'] ?? '',
    questionIds: List<String>.from(map['questionIds'] ?? []),
    duration: map['duration'] ?? 60,
    passingScore: map['passingScore'] ?? 70,
    category: map['category'] ?? '',
    isActive: map['isActive'] ?? true,
    createdBy: map['createdBy'] ?? '',
    createdAt: DateTime.parse(map['createdAt']),
    updatedAt: map['updatedAt'] != null ? DateTime.parse(map['updatedAt']) : null,
  );
}

class TestSession {
  final String id;
  final DateTime dateTime;
  final int maxAttendees;
  final List<String> bookedContractors;
  final String createdByTrainerId;
  final DateTime createdAt;
  final String? testTemplateId; // Link to the test template to use

  TestSession({
    required this.id,
    required this.dateTime,
    required this.maxAttendees,
    required this.bookedContractors,
    required this.createdByTrainerId,
    required this.createdAt,
    this.testTemplateId,
  });

  int get availableSlots => maxAttendees - bookedContractors.length;
  bool get isFull => bookedContractors.length >= maxAttendees;
  bool isBookedBy(String contractorId) => bookedContractors.contains(contractorId);

  Map<String, dynamic> toMap() => {
    'id': id,
    'dateTime': dateTime.toIso8601String(),
    'maxAttendees': maxAttendees,
    'bookedContractors': bookedContractors,
    'createdByTrainerId': createdByTrainerId,
    'createdAt': createdAt.toIso8601String(),
    'testTemplateId': testTemplateId,
  };

  factory TestSession.fromMap(Map<String, dynamic> map) => TestSession(
    id: map['id'] ?? '',
    dateTime: DateTime.parse(map['dateTime']),
    maxAttendees: map['maxAttendees'] ?? 0,
    bookedContractors: List<String>.from(map['bookedContractors'] ?? []),
    createdByTrainerId: map['createdByTrainerId'] ?? '',
    createdAt: map['createdAt'] != null ? DateTime.parse(map['createdAt']) : DateTime.now(),
    testTemplateId: map['testTemplateId'],
  );
}

class ScormPackage {
  final String id;
  final String title;
  final String description;
  final String fileSize;
  final DateTime uploadDate;
  final DateTime uploadedAt; // Alias for uploadDate
  final int courseCount;
  final String filename; // Added filename property
  final Map<String, dynamic> extractedFiles;

  ScormPackage({
    required this.id,
    required this.title,
    required this.description,
    required this.fileSize,
    required this.uploadDate,
    required this.courseCount,
    String? filename,
    this.extractedFiles = const {},
  }) : uploadedAt = uploadDate, filename = filename ?? '$title.zip';

  Map<String, dynamic> toMap() => {
    'id': id,
    'title': title,
    'description': description,
    'fileSize': fileSize,
    'uploadDate': uploadDate.toIso8601String(),
    'courseCount': courseCount,
    'filename': filename,
    'extractedFiles': extractedFiles,
  };

  factory ScormPackage.fromMap(Map<String, dynamic> map) => ScormPackage(
    id: map['id'] ?? '',
    title: map['title'] ?? '',
    description: map['description'] ?? '',
    fileSize: map['fileSize'] ?? '',
    uploadDate: DateTime.parse(map['uploadDate']),
    courseCount: map['courseCount'] ?? 0,
    filename: map['filename'],
    extractedFiles: map['extractedFiles'] ?? {},
  );
}
