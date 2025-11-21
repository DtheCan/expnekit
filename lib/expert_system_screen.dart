import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:flutter/services.dart';

class ExpertSystemScreen extends StatefulWidget {
  const ExpertSystemScreen({super.key});

  @override
  State<ExpertSystemScreen> createState() => _ExpertSystemScreenState();
}

class _ExpertSystemScreenState extends State<ExpertSystemScreen> {
  Map<String, dynamic>? _expertData;
  Map<String, dynamic>? _currentQuestion;
  List<Map<String, dynamic>> _history = [];
  bool _isLoading = true;
  String? _result;

  @override
  void initState() {
    super.initState();
    _loadExpertData();
  }

  Future<void> _loadExpertData() async {
    try {
      final String jsonString = await rootBundle.loadString('assets/expert_system_countries_for_relaxation.json');
      final Map<String, dynamic> data = json.decode(jsonString);
      
      setState(() {
        _expertData = data;
        _currentQuestion = _findQuestionById(1);
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading JSON: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  Map<String, dynamic>? _findQuestionById(int id) {
    if (_expertData == null) return null;
    
    final questions = _expertData!['questions'] as List;
    for (var question in questions) {
      if (question['id'] == id) {
        return question;
      }
    }
    return null;
  }

  void _selectAnswer(Map<String, dynamic> answer) {
    setState(() {
      _history.add({
        'question': _currentQuestion!['question'],
        'answer': answer['text'],
        'questionId': _currentQuestion!['id']
      });

      if (answer.containsKey('result')) {
        _result = answer['result'];
        _currentQuestion = null;
      } else {
        final nextQuestionId = answer['next_question'];
        _currentQuestion = _findQuestionById(nextQuestionId);
      }
    });
  }

  void _restartSystem() {
    setState(() {
      _currentQuestion = _findQuestionById(1);
      _history.clear();
      _result = null;
    });
  }

  void _goBack() {
    if (_history.isNotEmpty) {
      setState(() {
        _history.removeLast();
        if (_history.isNotEmpty) {
          final lastEntry = _history.last;
          _currentQuestion = _findQuestionById(lastEntry['questionId']);
        } else {
          _currentQuestion = _findQuestionById(1);
        }
        _result = null;
      });
    }
  }

  Widget _buildHistoryPanel() {
    if (_history.isEmpty) return Container();

    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'История выбора:',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 8),
            ..._history.asMap().entries.map((entry) {
              final index = entry.key;
              final item = entry.value;
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Text(
                  '${index + 1}. ${item['question']}\n   → ${item['answer']}',
                  style: const TextStyle(fontSize: 14),
                ),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildQuestionCard() {
    if (_currentQuestion == null) return Container();

    final answers = _currentQuestion!['answers'] as List;

    return Card(
      elevation: 4,
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _currentQuestion!['category'] ?? 'Вопрос',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              _currentQuestion!['question'],
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 24),
            ...answers.map((answer) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: ElevatedButton(
                  onPressed: () => _selectAnswer(answer),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.blue,
                    elevation: 2,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 16,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                      side: const BorderSide(color: Colors.blue),
                    ),
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          answer['text'],
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        if (answer['description'] != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            answer['description'],
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildResultCard() {
    if (_result == null) return Container();

    return Card(
      elevation: 4,
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Рекомендация:',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              _result!,
              style: const TextStyle(
                fontSize: 18,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 24),
            Center(
              child: ElevatedButton.icon(
                onPressed: _restartSystem,
                icon: const Icon(Icons.refresh),
                label: const Text('Начать заново'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 16,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Экспертная система выбора страны для отдыха'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        elevation: 4,
        actions: [
          if (_history.isNotEmpty || _result != null)
            IconButton(
              icon: const Icon(Icons.restart_alt),
              onPressed: _restartSystem,
              tooltip: 'Начать заново',
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // История выбора
                if (_history.isNotEmpty) _buildHistoryPanel(),
                
                // Основной контент
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        if (_result == null) _buildQuestionCard(),
                        if (_result != null) _buildResultCard(),
                      ],
                    ),
                  ),
                ),
                
                // Нижняя панель навигации
                if (_history.isNotEmpty && _result == null)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.grey[50],
                      border: Border(top: BorderSide(color: Colors.grey[300]!)),
                    ),
                    child: Row(
                      children: [
                        ElevatedButton.icon(
                          onPressed: _goBack,
                          icon: const Icon(Icons.arrow_back),
                          label: const Text('Назад'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.grey[300],
                            foregroundColor: Colors.black87,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Text(
                          'Шаг ${_history.length + 1}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w500,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
    );
  }
}