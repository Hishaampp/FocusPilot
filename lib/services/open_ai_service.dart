import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../models/task.dart';

class OpenAIService {
  // Get API key from environment variable
  static String get _apiKey => dotenv.env['OPENAI_API_KEY'] ?? '';
  
  static const String _baseUrl = 'https://api.openai.com/v1/chat/completions';
  static const String _model = 'gpt-3.5-turbo'; // or 'gpt-4' for better results
  
  // Timeout duration
  static const Duration _timeout = Duration(seconds: 30);

  /// Analyze task and get suggested category and priority
  /// 
  /// Returns a Map with:
  /// - 'category': TaskCategory
  /// - 'priority': TaskPriority
  /// - 'reasoning': String (optional explanation)
  Future<Map<String, dynamic>> analyzeTask(String taskDescription) async {
    try {
      print('🤖 Analyzing task with OpenAI: "$taskDescription"');

      // Validate input
      if (taskDescription.trim().isEmpty) {
        throw Exception('Task description cannot be empty');
      }

      // Check if API key is set
      if (_apiKey.isEmpty) {
        print('⚠️ OpenAI API key not set in .env file. Returning default values.');
        return _getDefaultSuggestion(taskDescription);
      }

      // Create the prompt
      final prompt = _buildPrompt(taskDescription);

      // Make API request
      final response = await _makeRequest(prompt);

      // Parse response
      final result = _parseResponse(response);

      print('✅ Task analysis complete: ${result['category'].displayName} / ${result['priority'].displayName}');

      return result;
    } catch (e) {
      print('❌ Error analyzing task: $e');
      
      // Return default suggestion on error
      return _getDefaultSuggestion(taskDescription);
    }
  }

  /// Build the prompt for OpenAI
  String _buildPrompt(String taskDescription) {
    return '''
You are a task management assistant. Analyze the following task and suggest:
1. Category (work, personal, health, or other)
2. Priority (high, medium, or low)

Task: "$taskDescription"

Rules:
- work: Professional tasks, meetings, projects, deadlines
- personal: Personal errands, social activities, hobbies
- health: Exercise, medical appointments, wellness
- other: Anything that doesn't fit above categories

- high: Urgent, time-sensitive, important deadlines
- medium: Important but not urgent, can be scheduled
- low: Nice to have, no immediate deadline

Respond ONLY with valid JSON in this exact format:
{
  "category": "work|personal|health|other",
  "priority": "high|medium|low",
  "reasoning": "Brief explanation"
}

Do not include any other text, markdown, or formatting.
''';
  }

  /// Make HTTP request to OpenAI API
  Future<String> _makeRequest(String prompt) async {
    final headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $_apiKey',
    };

    final body = jsonEncode({
      'model': _model,
      'messages': [
        {
          'role': 'system',
          'content': 'You are a helpful task management assistant that categorizes and prioritizes tasks. Always respond with valid JSON only.',
        },
        {
          'role': 'user',
          'content': prompt,
        }
      ],
      'temperature': 0.3, // Lower temperature for more consistent results
      'max_tokens': 150,
    });

    print('📤 Sending request to OpenAI...');

    final response = await http
        .post(
          Uri.parse(_baseUrl),
          headers: headers,
          body: body,
        )
        .timeout(_timeout);

    print('📥 Response status: ${response.statusCode}');

    if (response.statusCode == 200) {
      return response.body;
    } else if (response.statusCode == 401) {
      throw Exception('Invalid API key. Please check your OpenAI API key.');
    } else if (response.statusCode == 429) {
      throw Exception('Rate limit exceeded. Please try again later.');
    } else if (response.statusCode == 500) {
      throw Exception('OpenAI server error. Please try again later.');
    } else {
      throw Exception('OpenAI API error: ${response.statusCode} - ${response.body}');
    }
  }

  /// Parse OpenAI response and extract category/priority
  Map<String, dynamic> _parseResponse(String responseBody) {
    try {
      final jsonResponse = jsonDecode(responseBody);
      
      // Extract the content from OpenAI response
      final content = jsonResponse['choices'][0]['message']['content'] as String;
      
      print('🔍 Raw AI response: $content');

      // Clean up the content (remove markdown code blocks if present)
      String cleanContent = content.trim();
      cleanContent = cleanContent.replaceAll('```json', '');
      cleanContent = cleanContent.replaceAll('```', '');
      cleanContent = cleanContent.trim();

      // Parse the JSON content
      final analysis = jsonDecode(cleanContent);

      // Extract and validate category
      final categoryStr = (analysis['category'] as String).toLowerCase();
      final category = _parseCategory(categoryStr);

      // Extract and validate priority
      final priorityStr = (analysis['priority'] as String).toLowerCase();
      final priority = _parsePriority(priorityStr);

      // Extract reasoning (optional)
      final reasoning = analysis['reasoning'] as String? ?? '';

      return {
        'category': category,
        'priority': priority,
        'reasoning': reasoning,
      };
    } catch (e) {
      print('❌ Error parsing response: $e');
      throw Exception('Failed to parse OpenAI response: $e');
    }
  }

  /// Parse category string to TaskCategory enum
  TaskCategory _parseCategory(String categoryStr) {
    switch (categoryStr.toLowerCase()) {
      case 'work':
        return TaskCategory.work;
      case 'personal':
        return TaskCategory.personal;
      case 'health':
        return TaskCategory.health;
      case 'other':
        return TaskCategory.other;
      default:
        print('⚠️ Unknown category: $categoryStr, defaulting to other');
        return TaskCategory.other;
    }
  }

  /// Parse priority string to TaskPriority enum
  TaskPriority _parsePriority(String priorityStr) {
    switch (priorityStr.toLowerCase()) {
      case 'high':
        return TaskPriority.high;
      case 'medium':
        return TaskPriority.medium;
      case 'low':
        return TaskPriority.low;
      default:
        print('⚠️ Unknown priority: $priorityStr, defaulting to medium');
        return TaskPriority.medium;
    }
  }

  /// Get default suggestion when AI is unavailable
  Map<String, dynamic> _getDefaultSuggestion(String taskDescription) {
    print('📝 Using fallback logic for task analysis');

    final description = taskDescription.toLowerCase();

    // Simple keyword-based fallback logic
    TaskCategory category = TaskCategory.other;
    TaskPriority priority = TaskPriority.medium;

    // Category detection
    if (_containsAny(description, ['work', 'meeting', 'project', 'deadline', 'presentation', 'email', 'call', 'client'])) {
      category = TaskCategory.work;
    } else if (_containsAny(description, ['workout', 'exercise', 'gym', 'doctor', 'health', 'medical', 'appointment', 'checkup'])) {
      category = TaskCategory.health;
    } else if (_containsAny(description, ['buy', 'shopping', 'grocery', 'cook', 'clean', 'home', 'family', 'friend', 'hobby'])) {
      category = TaskCategory.personal;
    }

    // Priority detection
    if (_containsAny(description, ['urgent', 'asap', 'important', 'critical', 'emergency', 'today', 'now', 'deadline'])) {
      priority = TaskPriority.high;
    } else if (_containsAny(description, ['later', 'someday', 'maybe', 'eventually', 'when possible'])) {
      priority = TaskPriority.low;
    }

    return {
      'category': category,
      'priority': priority,
      'reasoning': 'Suggested based on keyword analysis (AI unavailable)',
    };
  }

  /// Helper method to check if text contains any of the keywords
  bool _containsAny(String text, List<String> keywords) {
    return keywords.any((keyword) => text.contains(keyword));
  }

  /// Analyze multiple tasks in batch (optional advanced feature)
  Future<List<Map<String, dynamic>>> analyzeBatch(List<String> taskDescriptions) async {
    final results = <Map<String, dynamic>>[];

    for (final description in taskDescriptions) {
      try {
        final result = await analyzeTask(description);
        results.add(result);
        
        // Add delay to avoid rate limits
        await Future.delayed(const Duration(milliseconds: 500));
      } catch (e) {
        print('❌ Error analyzing task in batch: $e');
        results.add(_getDefaultSuggestion(description));
      }
    }

    return results;
  }

  /// Test the API connection
  Future<bool> testConnection() async {
    try {
      print('🔌 Testing OpenAI connection...');
      
      if (_apiKey.isEmpty) {
        print('❌ No API key found in .env file');
        return false;
      }
      
      final result = await analyzeTask('Test task');
      
      if (result['category'] != null && result['priority'] != null) {
        print('✅ OpenAI connection successful!');
        return true;
      }
      
      return false;
    } catch (e) {
      print('❌ OpenAI connection failed: $e');
      return false;
    }
  }

  /// Get usage statistics (if you want to track API calls)
  static int _apiCallCount = 0;
  
  static int get apiCallCount => _apiCallCount;
  
  void _incrementCallCount() {
    _apiCallCount++;
  }

  static void resetCallCount() {
    _apiCallCount = 0;
  }
}