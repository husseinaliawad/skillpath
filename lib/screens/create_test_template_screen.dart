import 'package:flutter/material.dart';
import 'package:skillpath/models/test.dart';
import 'package:skillpath/services/auth_service.dart';
import 'package:skillpath/services/question_bank_service.dart';

class CreateTestTemplateScreen extends StatefulWidget {
  final TestTemplate? existingTemplate;
  
  const CreateTestTemplateScreen({super.key, this.existingTemplate});

  @override
  State<CreateTestTemplateScreen> createState() => _CreateTestTemplateScreenState();
}

class _CreateTestTemplateScreenState extends State<CreateTestTemplateScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _categoryController = TextEditingController();
  
  int _duration = 60; // minutes
  int _passingScore = 70; // percentage
  bool _isActive = true;
  bool _isLoading = false;
  
  List<TestQuestion> _allQuestions = [];
  List<TestQuestion> _selectedQuestions = [];
  String _searchQuery = '';
  String? _filterCategory;
  QuestionType? _filterType;

  @override
  void initState() {
    super.initState();
    _loadQuestions();
    if (widget.existingTemplate != null) {
      _loadExistingTemplate();
    }
  }

  void _loadQuestions() async {
    // Ensure the service is initialized
    await QuestionBankService().initialize();
    setState(() {
      _allQuestions = QuestionBankService().questions;
      print('DEBUG: Loaded ${_allQuestions.length} questions in Create Test Template');
    });
  }

  void _loadExistingTemplate() {
    final template = widget.existingTemplate!;
    _nameController.text = template.name;
    _descriptionController.text = template.description;
    _categoryController.text = template.category;
    _duration = template.duration;
    _passingScore = template.passingScore;
    _isActive = template.isActive;
    
    // Load selected questions
    final questionService = QuestionBankService();
    _selectedQuestions = questionService.getQuestionsByIds(template.questionIds);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _categoryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existingTemplate != null ? 'Edit Test Template' : 'Create Test Template'),
        actions: [
          TextButton(
            onPressed: _isLoading ? null : _saveTemplate,
            child: _isLoading 
              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
              : const Text('Save', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildBasicInfoSection(),
                    const SizedBox(height: 24),
                    _buildConfigurationSection(),
                    const SizedBox(height: 24),
                    _buildSelectedQuestionsSection(),
                    const SizedBox(height: 24),
                    _buildQuestionSelectionSection(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBasicInfoSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Basic Information',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _nameController,
          decoration: const InputDecoration(
            labelText: 'Template Name',
            border: OutlineInputBorder(),
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Please enter a template name';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _descriptionController,
          decoration: const InputDecoration(
            labelText: 'Description',
            border: OutlineInputBorder(),
            alignLabelWithHint: true,
          ),
          maxLines: 3,
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Please enter a description';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),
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
      ],
    );
  }

  Widget _buildConfigurationSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Test Configuration',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Duration: $_duration minutes',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  Slider(
                    value: _duration.toDouble(),
                    min: 15,
                    max: 180,
                    divisions: 33,
                    onChanged: (value) {
                      setState(() {
                        _duration = value.round();
                      });
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Passing Score: $_passingScore%',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  Slider(
                    value: _passingScore.toDouble(),
                    min: 50,
                    max: 100,
                    divisions: 10,
                    onChanged: (value) {
                      setState(() {
                        _passingScore = value.round();
                      });
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Switch(
              value: _isActive,
              onChanged: (value) {
                setState(() {
                  _isActive = value;
                });
              },
            ),
            const SizedBox(width: 8),
            const Text('Active Template'),
          ],
        ),
      ],
    );
  }

  Widget _buildSelectedQuestionsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text(
              'Selected Questions',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.blue,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${_selectedQuestions.length}',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
            const Spacer(),
            TextButton(
              onPressed: _selectedQuestions.isEmpty ? null : () {
                setState(() {
                  _selectedQuestions.clear();
                });
              },
              child: const Text('Clear All'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (_selectedQuestions.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              children: [
                Icon(Icons.quiz_outlined, size: 48, color: Colors.grey.shade400),
                const SizedBox(height: 8),
                Text(
                  'No questions selected',
                  style: TextStyle(color: Colors.grey.shade600),
                ),
                const Text(
                  'Browse and select questions below',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          )
        else
          Container(
            height: 200,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(8),
            ),
            child: ListView.separated(
              padding: const EdgeInsets.all(8),
              itemCount: _selectedQuestions.length,
              separatorBuilder: (context, index) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final question = _selectedQuestions[index];
                return ListTile(
                  dense: true,
                  title: Text(
                    question.question,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.blue.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          _getQuestionTypeLabel(question.type),
                          style: const TextStyle(fontSize: 10, color: Colors.blue),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(question.category, style: const TextStyle(fontSize: 12)),
                    ],
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.remove_circle, color: Colors.red),
                    onPressed: () {
                      setState(() {
                        _selectedQuestions.removeAt(index);
                      });
                    },
                  ),
                );
              },
            ),
          ),
      ],
    );
  }

  Widget _buildQuestionSelectionSection() {
    final filteredQuestions = _allQuestions.where((question) {
      if (_selectedQuestions.any((selected) => selected.id == question.id)) {
        return false; // Already selected
      }
      
      bool matchesSearch = _searchQuery.isEmpty ||
          question.question.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          question.category.toLowerCase().contains(_searchQuery.toLowerCase());
          
      bool matchesCategory = _filterCategory == null ||
          question.category == _filterCategory;
          
      bool matchesType = _filterType == null ||
          question.type == _filterType;
          
      return matchesSearch && matchesCategory && matchesType;
    }).toList();

    final categories = QuestionBankService().getUniqueCategories();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Add Questions',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        TextField(
          decoration: const InputDecoration(
            hintText: 'Search questions...',
            prefixIcon: Icon(Icons.search),
            border: OutlineInputBorder(),
          ),
          onChanged: (value) {
            setState(() {
              _searchQuery = value;
            });
          },
        ),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _buildFilterChip('All Categories', _filterCategory == null, () {
                setState(() {
                  _filterCategory = null;
                });
              }),
              const SizedBox(width: 8),
              ...categories.map((category) => Padding(
                padding: const EdgeInsets.only(right: 8),
                child: _buildFilterChip(category, _filterCategory == category, () {
                  setState(() {
                    _filterCategory = _filterCategory == category ? null : category;
                  });
                }),
              )),
              const SizedBox(width: 16),
              _buildFilterChip('All Types', _filterType == null, () {
                setState(() {
                  _filterType = null;
                });
              }),
              const SizedBox(width: 8),
              ...QuestionType.values.map((type) => Padding(
                padding: const EdgeInsets.only(right: 8),
                child: _buildFilterChip(_getQuestionTypeLabel(type), _filterType == type, () {
                  setState(() {
                    _filterType = _filterType == type ? null : type;
                  });
                }),
              )),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          height: 300,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(8),
          ),
          child: filteredQuestions.isEmpty
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.search_off, size: 48, color: Colors.grey.shade400),
                    const SizedBox(height: 8),
                    Text(
                      'No questions found',
                      style: TextStyle(color: Colors.grey.shade600),
                    ),
                  ],
                ),
              )
            : ListView.separated(
                padding: const EdgeInsets.all(8),
                itemCount: filteredQuestions.length,
                separatorBuilder: (context, index) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final question = filteredQuestions[index];
                  return ListTile(
                    dense: true,
                    title: Text(
                      question.question,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.blue.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            _getQuestionTypeLabel(question.type),
                            style: const TextStyle(fontSize: 10, color: Colors.blue),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(question.category, style: const TextStyle(fontSize: 12)),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: _getDifficultyColor(question.difficultyLevel),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            _getDifficultyLabel(question.difficultyLevel),
                            style: const TextStyle(fontSize: 10, color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.add_circle, color: Colors.green),
                      onPressed: () {
                        setState(() {
                          _selectedQuestions.add(question);
                          print('DEBUG: Added question: ${question.question}');
                          print('DEBUG: Selected questions count: ${_selectedQuestions.length}');
                        });
                      },
                    ),
                  );
                },
              ),
        ),
      ],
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
        return 'MC';
      case QuestionType.fillInTheBlank:
        return 'Fill';
      case QuestionType.trueFalse:
        return 'T/F';
      case QuestionType.essay:
        return 'Essay';
    }
  }

  String _getDifficultyLabel(int difficulty) {
    switch (difficulty) {
      case 1: return 'VE';
      case 2: return 'E';
      case 3: return 'M';
      case 4: return 'H';
      case 5: return 'VH';
      default: return 'M';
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

  Future<void> _saveTemplate() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedQuestions.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select at least one question')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final template = TestTemplate(
        id: widget.existingTemplate?.id ?? 'template_${DateTime.now().millisecondsSinceEpoch}',
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
        questionIds: _selectedQuestions.map((q) => q.id).toList(),
        duration: _duration,
        passingScore: _passingScore,
        category: _categoryController.text.trim(),
        isActive: _isActive,
        createdBy: AuthService().currentUser?.id ?? '',
        createdAt: widget.existingTemplate?.createdAt ?? DateTime.now(),
      );

      if (widget.existingTemplate != null) {
        await QuestionBankService().updateTestTemplate(template);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Test template updated successfully!')),
          );
        }
      } else {
        await QuestionBankService().addTestTemplate(template);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Test template created successfully!')),
          );
        }
      }

      if (mounted) {
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving template: $e')),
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