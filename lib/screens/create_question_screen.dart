import 'package:flutter/material.dart';
import 'package:skillpath/models/test.dart';
import 'package:skillpath/services/auth_service.dart';
import 'package:skillpath/services/question_bank_service.dart';

class CreateQuestionScreen extends StatefulWidget {
  final TestQuestion? existingQuestion;
  
  const CreateQuestionScreen({super.key, this.existingQuestion});

  @override
  State<CreateQuestionScreen> createState() => _CreateQuestionScreenState();
}

class _CreateQuestionScreenState extends State<CreateQuestionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _questionController = TextEditingController();
  final _explanationController = TextEditingController();
  final _correctAnswerController = TextEditingController();
  final _categoryController = TextEditingController();
  
  List<TextEditingController> _optionControllers = [];
  QuestionType _selectedType = QuestionType.multipleChoice;
  int _selectedDifficulty = 1;
  int _correctAnswerIndex = 0;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _initializeControllers();
    if (widget.existingQuestion != null) {
      _loadExistingQuestion();
    }
  }

  void _initializeControllers() {
    // Initialize with 4 options for multiple choice
    for (int i = 0; i < 4; i++) {
      _optionControllers.add(TextEditingController());
    }
  }

  void _loadExistingQuestion() {
    final question = widget.existingQuestion!;
    _questionController.text = question.question;
    _explanationController.text = question.explanation ?? '';
    _categoryController.text = question.category;
    _selectedType = question.type;
    _selectedDifficulty = question.difficultyLevel;
    
    if (question.type == QuestionType.multipleChoice) {
      for (int i = 0; i < question.options.length && i < _optionControllers.length; i++) {
        _optionControllers[i].text = question.options[i];
      }
      _correctAnswerIndex = question.correctAnswerIndex;
    } else {
      _correctAnswerController.text = question.correctAnswer ?? '';
    }
  }

  @override
  void dispose() {
    _questionController.dispose();
    _explanationController.dispose();
    _correctAnswerController.dispose();
    _categoryController.dispose();
    for (final controller in _optionControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existingQuestion != null ? 'Edit Question' : 'Create Question'),
        actions: [
          TextButton(
            onPressed: _isLoading ? null : _saveQuestion,
            child: _isLoading 
              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
              : const Text('Save', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildQuestionTypeSelector(),
              const SizedBox(height: 24),
              _buildQuestionInput(),
              const SizedBox(height: 16),
              _buildCategoryInput(),
              const SizedBox(height: 16),
              _buildDifficultySelector(),
              const SizedBox(height: 24),
              _buildAnswerSection(),
              const SizedBox(height: 16),
              _buildExplanationInput(),
              const SizedBox(height: 32),
              _buildPreview(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuestionTypeSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Question Type',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          children: QuestionType.values.map((type) {
            final isSelected = _selectedType == type;
            return ChoiceChip(
              label: Text(_getQuestionTypeLabel(type)),
              selected: isSelected,
              onSelected: (selected) {
                if (selected) {
                  setState(() {
                    _selectedType = type;
                    if (type != QuestionType.multipleChoice) {
                      _correctAnswerIndex = 0;
                    }
                  });
                }
              },
            );
          }).toList(),
        ),
      ],
    );
  }

  String _getQuestionTypeLabel(QuestionType type) {
    switch (type) {
      case QuestionType.multipleChoice:
        return 'Multiple Choice';
      case QuestionType.fillInTheBlank:
        return 'Fill in the Blank';
      case QuestionType.trueFalse:
        return 'True/False';
      case QuestionType.essay:
        return 'Essay';
    }
  }

  Widget _buildQuestionInput() {
    return TextFormField(
      controller: _questionController,
      decoration: const InputDecoration(
        labelText: 'Question',
        border: OutlineInputBorder(),
        alignLabelWithHint: true,
      ),
      maxLines: 3,
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Please enter a question';
        }
        return null;
      },
    );
  }

  Widget _buildCategoryInput() {
    final categories = QuestionBankService().getUniqueCategories();
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          controller: _categoryController,
          decoration: const InputDecoration(
            labelText: 'Category',
            border: OutlineInputBorder(),
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Please enter a category';
            }
            return null;
          },
        ),
        if (categories.isNotEmpty) ...[
          const SizedBox(height: 8),
          const Text('Existing categories:', style: TextStyle(fontSize: 12, color: Colors.grey)),
          const SizedBox(height: 4),
          Wrap(
            spacing: 4,
            children: categories.map((category) => 
              ActionChip(
                label: Text(category, style: const TextStyle(fontSize: 11)),
                onPressed: () => _categoryController.text = category,
              ),
            ).toList(),
          ),
        ],
      ],
    );
  }

  Widget _buildDifficultySelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Difficulty Level',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: Slider(
                value: _selectedDifficulty.toDouble(),
                min: 1,
                max: 5,
                divisions: 4,
                label: _getDifficultyLabel(_selectedDifficulty),
                onChanged: (value) {
                  setState(() {
                    _selectedDifficulty = value.round();
                  });
                },
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: _getDifficultyColor(_selectedDifficulty),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                _getDifficultyLabel(_selectedDifficulty),
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ],
    );
  }

  String _getDifficultyLabel(int difficulty) {
    switch (difficulty) {
      case 1: return 'Very Easy';
      case 2: return 'Easy';
      case 3: return 'Medium';
      case 4: return 'Hard';
      case 5: return 'Very Hard';
      default: return 'Medium';
    }
  }

  Color _getDifficultyColor(int difficulty) {
    switch (difficulty) {
      case 1: return Colors.green;
      case 2: return Colors.lightGreen;
      case 3: return Colors.orange;
      case 4: return Colors.deepOrange;
      case 5: return Colors.red;
      default: return Colors.orange;
    }
  }

  Widget _buildAnswerSection() {
    switch (_selectedType) {
      case QuestionType.multipleChoice:
        return _buildMultipleChoiceSection();
      case QuestionType.fillInTheBlank:
        return _buildFillInTheBlankSection();
      case QuestionType.trueFalse:
        return _buildTrueFalseSection();
      case QuestionType.essay:
        return _buildEssaySection();
    }
  }

  Widget _buildMultipleChoiceSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Answer Options',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 12),
        ...List.generate(_optionControllers.length, (index) =>
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              children: [
                Radio<int>(
                  value: index,
                  groupValue: _correctAnswerIndex,
                  onChanged: (value) {
                    setState(() {
                      _correctAnswerIndex = value!;
                    });
                  },
                ),
                Expanded(
                  child: TextFormField(
                    controller: _optionControllers[index],
                    decoration: InputDecoration(
                      labelText: 'Option ${index + 1}',
                      border: const OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter option ${index + 1}';
                      }
                      return null;
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFillInTheBlankSection() {
    return TextFormField(
      controller: _correctAnswerController,
      decoration: const InputDecoration(
        labelText: 'Correct Answer',
        border: OutlineInputBorder(),
        helperText: 'Enter the correct answer for the fill-in-the-blank question',
      ),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Please enter the correct answer';
        }
        return null;
      },
    );
  }

  Widget _buildTrueFalseSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Correct Answer',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: RadioListTile<String>(
                title: const Text('True'),
                value: 'true',
                groupValue: _correctAnswerController.text.toLowerCase(),
                onChanged: (value) {
                  setState(() {
                    _correctAnswerController.text = value!;
                  });
                },
              ),
            ),
            Expanded(
              child: RadioListTile<String>(
                title: const Text('False'),
                value: 'false',
                groupValue: _correctAnswerController.text.toLowerCase(),
                onChanged: (value) {
                  setState(() {
                    _correctAnswerController.text = value!;
                  });
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildEssaySection() {
    return const Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(Icons.info, color: Colors.blue),
            SizedBox(height: 8),
            Text(
              'Essay questions require manual grading by trainers.',
              style: TextStyle(fontSize: 14, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExplanationInput() {
    return TextFormField(
      controller: _explanationController,
      decoration: const InputDecoration(
        labelText: 'Explanation (Optional)',
        border: OutlineInputBorder(),
        alignLabelWithHint: true,
        helperText: 'Provide an explanation for the correct answer',
      ),
      maxLines: 3,
    );
  }

  Widget _buildPreview() {
    if (_questionController.text.trim().isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Preview',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 12),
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
                        color: Colors.blue.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        _getQuestionTypeLabel(_selectedType),
                        style: const TextStyle(fontSize: 12, color: Colors.blue),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: _getDifficultyColor(_selectedDifficulty),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        _getDifficultyLabel(_selectedDifficulty),
                        style: const TextStyle(fontSize: 12, color: Colors.white),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  _questionController.text,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 12),
                _buildPreviewAnswers(),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPreviewAnswers() {
    switch (_selectedType) {
      case QuestionType.multipleChoice:
        return Column(
          children: List.generate(_optionControllers.length, (index) {
            final text = _optionControllers[index].text.trim();
            if (text.isEmpty) return const SizedBox.shrink();
            
            final isCorrect = index == _correctAnswerIndex;
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isCorrect ? Colors.green.withValues(alpha: 0.1) : Colors.grey.withValues(alpha: 0.1),
                border: Border.all(
                  color: isCorrect ? Colors.green : Colors.grey.shade300,
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Text('${String.fromCharCode(65 + index)}. '),
                  Expanded(child: Text(text)),
                  if (isCorrect) const Icon(Icons.check, color: Colors.green, size: 16),
                ],
              ),
            );
          }),
        );
      case QuestionType.fillInTheBlank:
      case QuestionType.trueFalse:
        final answer = _correctAnswerController.text.trim();
        if (answer.isEmpty) return const SizedBox.shrink();
        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.green.withValues(alpha: 0.1),
            border: Border.all(color: Colors.green),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              const Icon(Icons.check, color: Colors.green, size: 16),
              const SizedBox(width: 8),
              Text('Correct Answer: $answer'),
            ],
          ),
        );
      case QuestionType.essay:
        return const Text(
          'Essay answers will be evaluated manually by trainers.',
          style: TextStyle(fontStyle: FontStyle.italic, color: Colors.grey),
        );
    }
  }

  Future<void> _saveQuestion() async {
    if (!_formKey.currentState!.validate()) return;

    // Validate type-specific requirements
    if (_selectedType == QuestionType.multipleChoice) {
      bool hasEmptyOption = false;
      for (final controller in _optionControllers) {
        if (controller.text.trim().isEmpty) {
          hasEmptyOption = true;
          break;
        }
      }
      if (hasEmptyOption) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please fill in all answer options')),
        );
        return;
      }
    } else if (_selectedType != QuestionType.essay && _correctAnswerController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please provide the correct answer')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final question = TestQuestion(
        id: widget.existingQuestion?.id ?? 'q_${DateTime.now().millisecondsSinceEpoch}',
        question: _questionController.text.trim(),
        options: _selectedType == QuestionType.multipleChoice 
          ? _optionControllers.map((c) => c.text.trim()).toList()
          : [],
        correctAnswerIndex: _selectedType == QuestionType.multipleChoice ? _correctAnswerIndex : -1,
        correctAnswer: _selectedType != QuestionType.multipleChoice && _selectedType != QuestionType.essay
          ? _correctAnswerController.text.trim()
          : null,
        category: _categoryController.text.trim(),
        type: _selectedType,
        explanation: _explanationController.text.trim().isNotEmpty 
          ? _explanationController.text.trim() 
          : null,
        difficultyLevel: _selectedDifficulty,
        createdBy: AuthService().currentUser?.id ?? '',
        createdAt: widget.existingQuestion?.createdAt ?? DateTime.now(),
      );

      if (widget.existingQuestion != null) {
        await QuestionBankService().updateQuestion(question);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Question updated successfully!')),
          );
        }
      } else {
        await QuestionBankService().addQuestion(question);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Question created successfully!')),
          );
        }
      }

      if (mounted) {
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving question: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
}