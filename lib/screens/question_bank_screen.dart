import 'package:flutter/material.dart';
import 'package:skillpath/models/test.dart';
import 'package:skillpath/services/question_bank_service.dart';
import 'package:skillpath/screens/create_question_screen.dart';

class QuestionBankScreen extends StatefulWidget {
  const QuestionBankScreen({super.key});

  @override
  State<QuestionBankScreen> createState() => _QuestionBankScreenState();
}

class _QuestionBankScreenState extends State<QuestionBankScreen> {
  List<TestQuestion> _questions = [];
  List<TestQuestion> _filteredQuestions = [];
  String _searchQuery = '';
  String? _selectedCategory;
  QuestionType? _selectedType;
  int? _selectedDifficulty;

  @override
  void initState() {
    super.initState();
    _loadQuestions();
  }

  void _loadQuestions() {
    setState(() {
      _questions = QuestionBankService().questions;
      _applyFilters();
    });
  }

  void _applyFilters() {
    _filteredQuestions = _questions.where((question) {
      bool matchesSearch = _searchQuery.isEmpty ||
          question.question.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          question.category.toLowerCase().contains(_searchQuery.toLowerCase());

      bool matchesCategory = _selectedCategory == null ||
          question.category == _selectedCategory;

      bool matchesType = _selectedType == null ||
          question.type == _selectedType;

      bool matchesDifficulty = _selectedDifficulty == null ||
          question.difficultyLevel == _selectedDifficulty;

      return matchesSearch && matchesCategory && matchesType && matchesDifficulty;
    }).toList();

    // Sort by creation date (newest first)
    _filteredQuestions.sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Question Bank'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (context) => const CreateQuestionScreen()),
            ).then((_) => _loadQuestions()),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildSearchAndFilters(),
          Expanded(
            child: _filteredQuestions.isEmpty 
              ? _buildEmptyState()
              : _buildQuestionsList(),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchAndFilters() {
    final categories = QuestionBankService().getUniqueCategories();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
      ),
      child: Column(
        children: [
          TextField(
            decoration: const InputDecoration(
              hintText: 'Search questions...',
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(),
              contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
            onChanged: (value) {
              setState(() {
                _searchQuery = value;
                _applyFilters();
              });
            },
          ),
          const SizedBox(height: 16),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildFilterChip(
                  'All Categories',
                  _selectedCategory == null,
                  () => setState(() {
                    _selectedCategory = null;
                    _applyFilters();
                  }),
                ),
                const SizedBox(width: 8),
                ...categories.map((category) => Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: _buildFilterChip(
                    category,
                    _selectedCategory == category,
                    () => setState(() {
                      _selectedCategory = _selectedCategory == category ? null : category;
                      _applyFilters();
                    }),
                  ),
                )),
                const SizedBox(width: 16),
                _buildFilterChip(
                  'All Types',
                  _selectedType == null,
                  () => setState(() {
                    _selectedType = null;
                    _applyFilters();
                  }),
                ),
                const SizedBox(width: 8),
                ...QuestionType.values.map((type) => Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: _buildFilterChip(
                    _getQuestionTypeLabel(type),
                    _selectedType == type,
                    () => setState(() {
                      _selectedType = _selectedType == type ? null : type;
                      _applyFilters();
                    }),
                  ),
                )),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, bool isSelected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? Colors.blue : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: isSelected ? Colors.blue : Colors.grey.shade300),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.grey.shade700,
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ),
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

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.quiz_outlined,
            size: 64,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 16),
          Text(
            _searchQuery.isNotEmpty || _selectedCategory != null || _selectedType != null
              ? 'No questions match your search criteria'
              : 'No questions available',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 8),
          if (_searchQuery.isEmpty && _selectedCategory == null && _selectedType == null) ...[
            Text(
              'Start by creating your first question',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade500,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => const CreateQuestionScreen()),
              ).then((_) => _loadQuestions()),
              icon: const Icon(Icons.add),
              label: const Text('Create Question'),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildQuestionsList() {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: _filteredQuestions.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final question = _filteredQuestions[index];
        return _buildQuestionCard(question);
      },
    );
  }

  Widget _buildQuestionCard(TestQuestion question) {
    return Card(
      elevation: 2,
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
                    _getQuestionTypeLabel(question.type),
                    style: const TextStyle(fontSize: 11, color: Colors.blue),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.green.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    question.category,
                    style: const TextStyle(fontSize: 11, color: Colors.green),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getDifficultyColor(question.difficultyLevel),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _getDifficultyLabel(question.difficultyLevel),
                    style: const TextStyle(fontSize: 11, color: Colors.white),
                  ),
                ),
                const Spacer(),
                PopupMenuButton<String>(
                  onSelected: (value) => _handleQuestionAction(value, question),
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(Icons.edit, size: 16),
                          SizedBox(width: 8),
                          Text('Edit'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete, size: 16, color: Colors.red),
                          SizedBox(width: 8),
                          Text('Delete', style: TextStyle(color: Colors.red)),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              question.question,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 12),
            _buildAnswerPreview(question),
            if (question.explanation != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.blue.withValues(alpha: 0.2)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.lightbulb_outline, size: 16, color: Colors.blue),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        question.explanation!,
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey.shade700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 8),
            Text(
              'Created: ${_formatDate(question.createdAt)}',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnswerPreview(TestQuestion question) {
    switch (question.type) {
      case QuestionType.multipleChoice:
        return Column(
          children: List.generate(question.options.length, (index) {
            final isCorrect = index == question.correctAnswerIndex;
            return Container(
              margin: const EdgeInsets.only(bottom: 4),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isCorrect 
                  ? Colors.green.withValues(alpha: 0.1)
                  : Colors.grey.withValues(alpha: 0.05),
                border: Border.all(
                  color: isCorrect ? Colors.green : Colors.grey.shade200,
                ),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Row(
                children: [
                  Text(
                    '${String.fromCharCode(65 + index)}. ',
                    style: TextStyle(
                      fontWeight: isCorrect ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      question.options[index],
                      style: TextStyle(
                        fontWeight: isCorrect ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  ),
                  if (isCorrect) const Icon(Icons.check, color: Colors.green, size: 16),
                ],
              ),
            );
          }),
        );
      case QuestionType.fillInTheBlank:
      case QuestionType.trueFalse:
        return Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.green.withValues(alpha: 0.1),
            border: Border.all(color: Colors.green),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Row(
            children: [
              const Icon(Icons.check, color: Colors.green, size: 16),
              const SizedBox(width: 8),
              Text('Answer: ${question.correctAnswer}'),
            ],
          ),
        );
      case QuestionType.essay:
        return Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.orange.withValues(alpha: 0.1),
            border: Border.all(color: Colors.orange),
            borderRadius: BorderRadius.circular(4),
          ),
          child: const Row(
            children: [
              Icon(Icons.edit, color: Colors.orange, size: 16),
              SizedBox(width: 8),
              Text('Manual grading required'),
            ],
          ),
        );
    }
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

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  void _handleQuestionAction(String action, TestQuestion question) {
    switch (action) {
      case 'edit':
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => CreateQuestionScreen(existingQuestion: question),
          ),
        ).then((_) => _loadQuestions());
        break;
      case 'delete':
        _showDeleteDialog(question);
        break;
    }
  }

  void _showDeleteDialog(TestQuestion question) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Question'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Are you sure you want to delete this question?'),
            const SizedBox(height: 8),
            Text(
              question.question,
              style: const TextStyle(fontStyle: FontStyle.italic),
            ),
            const SizedBox(height: 8),
            const Text(
              'This action cannot be undone. The question will also be removed from any test templates that use it.',
              style: TextStyle(fontSize: 12, color: Colors.red),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              await QuestionBankService().deleteQuestion(question.id);
              if (mounted) {
                Navigator.of(context).pop();
                _loadQuestions();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Question deleted successfully')),
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}