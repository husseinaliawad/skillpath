class OnlineCourse {
  final String id;
  final String title;
  final String description;
  final String imageUrl;
  final List<CourseModule> modules;
  final int estimatedMinutes;
  final DateTime createdAt;

  OnlineCourse({
    required this.id,
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.modules,
    required this.estimatedMinutes,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'imageUrl': imageUrl,
    'modules': modules.map((m) => m.toJson()).toList(),
    'estimatedMinutes': estimatedMinutes,
    'createdAt': createdAt.millisecondsSinceEpoch,
  };

  factory OnlineCourse.fromJson(Map<String, dynamic> json) => OnlineCourse(
    id: json['id'] as String,
    title: json['title'] as String,
    description: json['description'] as String,
    imageUrl: json['imageUrl'] as String,
    modules: (json['modules'] as List<dynamic>)
        .map((m) => CourseModule.fromJson(m as Map<String, dynamic>))
        .toList(),
    estimatedMinutes: json['estimatedMinutes'] as int,
    createdAt: DateTime.fromMillisecondsSinceEpoch(json['createdAt'] as int),
  );

  OnlineCourse copyWith({
    String? id,
    String? title,
    String? description,
    String? imageUrl,
    List<CourseModule>? modules,
    int? estimatedMinutes,
    DateTime? createdAt,
  }) => OnlineCourse(
    id: id ?? this.id,
    title: title ?? this.title,
    description: description ?? this.description,
    imageUrl: imageUrl ?? this.imageUrl,
    modules: modules ?? this.modules,
    estimatedMinutes: estimatedMinutes ?? this.estimatedMinutes,
    createdAt: createdAt ?? this.createdAt,
  );
}

class CourseModule {
  final String id;
  final String title;
  final String content; // HTML content or markdown
  final String type; // 'text', 'video', 'image'
  final int orderIndex;
  final int estimatedDuration; // in minutes

  CourseModule({
    required this.id,
    required this.title,
    required this.content,
    required this.type,
    required this.orderIndex,
    this.estimatedDuration = 5, // default 5 minutes
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'content': content,
    'type': type,
    'orderIndex': orderIndex,
    'estimatedDuration': estimatedDuration,
  };

  factory CourseModule.fromJson(Map<String, dynamic> json) => CourseModule(
    id: json['id'] as String,
    title: json['title'] as String,
    content: json['content'] as String,
    type: json['type'] as String,
    orderIndex: json['orderIndex'] as int,
    estimatedDuration: json['estimatedDuration'] as int? ?? 5,
  );

  CourseModule copyWith({
    String? id,
    String? title,
    String? content,
    String? type,
    int? orderIndex,
    int? estimatedDuration,
  }) => CourseModule(
    id: id ?? this.id,
    title: title ?? this.title,
    content: content ?? this.content,
    type: type ?? this.type,
    orderIndex: orderIndex ?? this.orderIndex,
    estimatedDuration: estimatedDuration ?? this.estimatedDuration,
  );
}

class CourseProgress {
  final String courseId;
  final String contractorId;
  final List<String> completedModules;
  final DateTime startedAt;
  final DateTime? completedAt;
  final bool isCompleted;
  final Map<String, dynamic> quizResults; // Store quiz results after course

  CourseProgress({
    required this.courseId,
    required this.contractorId,
    required this.completedModules,
    required this.startedAt,
    this.completedAt,
    required this.isCompleted,
    this.quizResults = const {},
  });

  Map<String, dynamic> toJson() => {
    'courseId': courseId,
    'contractorId': contractorId,
    'completedModules': completedModules,
    'startedAt': startedAt.millisecondsSinceEpoch,
    'completedAt': completedAt?.millisecondsSinceEpoch,
    'isCompleted': isCompleted,
    'quizResults': quizResults,
  };

  factory CourseProgress.fromJson(Map<String, dynamic> json) => CourseProgress(
    courseId: json['courseId'] as String,
    contractorId: json['contractorId'] as String,
    completedModules: (json['completedModules'] as List<dynamic>).cast<String>(),
    startedAt: DateTime.fromMillisecondsSinceEpoch(json['startedAt'] as int),
    completedAt: json['completedAt'] != null 
        ? DateTime.fromMillisecondsSinceEpoch(json['completedAt'] as int)
        : null,
    isCompleted: json['isCompleted'] as bool,
    quizResults: json['quizResults'] as Map<String, dynamic>? ?? {},
  );

  CourseProgress copyWith({
    String? courseId,
    String? contractorId,
    List<String>? completedModules,
    DateTime? startedAt,
    DateTime? completedAt,
    bool? isCompleted,
    Map<String, dynamic>? quizResults,
  }) => CourseProgress(
    courseId: courseId ?? this.courseId,
    contractorId: contractorId ?? this.contractorId,
    completedModules: completedModules ?? this.completedModules,
    startedAt: startedAt ?? this.startedAt,
    completedAt: completedAt ?? this.completedAt,
    isCompleted: isCompleted ?? this.isCompleted,
    quizResults: quizResults ?? this.quizResults,
  );

  double get progressPercentage {
    final totalModules = completedModules.length;
    if (totalModules == 0) return 0.0;
    return completedModules.length / totalModules * 100;
  }
}

class CourseQuiz {
  final String courseId;
  final List<CourseQuizQuestion> questions;
  final int passingScore; // percentage needed to pass
  final int timeLimit; // in minutes

  CourseQuiz({
    required this.courseId,
    required this.questions,
    this.passingScore = 80,
    this.timeLimit = 15,
  });

  Map<String, dynamic> toJson() => {
    'courseId': courseId,
    'questions': questions.map((q) => q.toJson()).toList(),
    'passingScore': passingScore,
    'timeLimit': timeLimit,
  };

  factory CourseQuiz.fromJson(Map<String, dynamic> json) => CourseQuiz(
    courseId: json['courseId'] as String,
    questions: (json['questions'] as List<dynamic>)
        .map((q) => CourseQuizQuestion.fromJson(q as Map<String, dynamic>))
        .toList(),
    passingScore: json['passingScore'] as int? ?? 80,
    timeLimit: json['timeLimit'] as int? ?? 15,
  );
}

class CourseQuizQuestion {
  final String id;
  final String question;
  final List<String> options;
  final int correctAnswerIndex;
  final String explanation;

  CourseQuizQuestion({
    required this.id,
    required this.question,
    required this.options,
    required this.correctAnswerIndex,
    required this.explanation,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'question': question,
    'options': options,
    'correctAnswerIndex': correctAnswerIndex,
    'explanation': explanation,
  };

  factory CourseQuizQuestion.fromJson(Map<String, dynamic> json) => CourseQuizQuestion(
    id: json['id'] as String,
    question: json['question'] as String,
    options: (json['options'] as List<dynamic>).cast<String>(),
    correctAnswerIndex: json['correctAnswerIndex'] as int,
    explanation: json['explanation'] as String,
  );
}