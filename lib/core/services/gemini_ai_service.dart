import 'dart:convert';
import 'dart:developer';
import 'package:http/http.dart' as http;
import '../utils/schedule_parser.dart';
import '../../models/task_item.dart';

class GeminiAIService {
  static final GeminiAIService _instance = GeminiAIService._internal();
  factory GeminiAIService() => _instance;
  GeminiAIService._internal();

  String _apiKey = '';

  void setApiKey(String key) {
    _apiKey = key;
  }

  /// Parses messy unstructured text schedule into structured TaskItems using Gemini API
  /// Falls back smoothly to offline intelligent regex/heuristic parser if no network/key
  Future<List<TaskItem>> parseScheduleWithAI(String input, {DateTime? targetDate}) async {
    if (_apiKey.isEmpty) {
      log("No Gemini API key provided. Using offline intelligent schedule parser.");
      return ScheduleParser.parseText(input, targetDate: targetDate);
    }

    final prompt = """
You are an expert schedule extraction engine. Extract all events from the following input into a strict JSON array:
[
  {
    "title": "Task title",
    "startTime": "HH:mm" (24-hour format e.g. 06:00, 18:30),
    "endTime": "HH:mm" or null,
    "category": "study" | "gym" | "work" | "sleep" | "meal" | "meeting" | "health" | "leisure" | "other",
    "priority": "low" | "medium" | "high" | "urgent",
    "durationMinutes": 60
  }
]

Input text:
$input
""";

    try {
      final url = Uri.parse(
        'https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent?key=$_apiKey',
      );

      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'contents': [
            {
              'parts': [
                {'text': prompt}
              ]
            }
          ]
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final content = data['candidates'][0]['content']['parts'][0]['text'] as String;
        // Clean JSON markdown block
        final cleanJson = content.replaceAll(RegExp(r'```(?:json)?'), '').trim();
        final List<dynamic> jsonList = jsonDecode(cleanJson);

        // Convert to TaskItems
        final List<TaskItem> tasks = [];
        for (final item in jsonList) {
          final taskRawText = "${item['startTime']} ${item['title']}";
          final parsed = ScheduleParser.parseText(taskRawText, targetDate: targetDate);
          if (parsed.isNotEmpty) {
            tasks.add(parsed.first);
          }
        }
        return tasks.isNotEmpty ? tasks : ScheduleParser.parseText(input, targetDate: targetDate);
      }
    } catch (e) {
      log("Gemini API error ($e). Falling back to offline schedule parser.");
    }

    return ScheduleParser.parseText(input, targetDate: targetDate);
  }

  /// Generates a curated daily routine based on a user goal or prompt
  Future<String> generateRoutine({
    required String goalType, // "study", "gym", "work", "custom"
    required String promptDetails,
  }) async {
    if (_apiKey.isNotEmpty) {
      try {
        final url = Uri.parse(
          'https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent?key=$_apiKey',
        );

        final systemPrompt = """
Generate a realistic, high-performance daily timetable for: $goalType.
User notes: $promptDetails.
Format output strictly as clean line-by-line timetable like:
06:00 AM Wake Up & Hydrate
06:30 AM Morning Workout
07:30 AM Healthy Breakfast
...
""";

        final response = await http.post(
          url,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'contents': [
              {
                'parts': [
                  {'text': systemPrompt}
                ]
              }
            ]
          }),
        );

        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          return data['candidates'][0]['content']['parts'][0]['text'] as String;
        }
      } catch (e) {
        log("Error generating routine with Gemini: $e");
      }
    }

    // High quality offline template fallback
    switch (goalType.toLowerCase()) {
      case 'gym':
        return """06:00 AM Wake Up & Pre-Workout Drink
06:30 AM Gym - Heavy Compound Lifts & Cardio
08:00 AM Post-Workout Protein Shake & Breakfast
09:00 AM Deep Focus Work Session
01:00 PM Healthy High-Protein Lunch
02:00 PM Afternoon Work & Team Meetings
05:30 PM Mobility Stretch & 20m Walk
07:30 PM Nutritious Dinner
10:00 PM Wind Down & Sleep""";
      case 'study':
        return """06:30 AM Wake Up & Morning Sunlight
07:00 AM Light Breakfast & Coffee
08:00 AM Study Session 1: Core AI & Mathematics
11:00 AM Break & Hydration
11:30 AM Study Session 2: Coding & Machine Learning Labs
01:30 PM Lunch & Rest
03:00 PM Study Session 3: Research Papers & Revision
05:30 PM Outdoor Walk / Exercise
07:00 PM Dinner
08:30 PM Flashcards & Day Review
10:30 PM Sleep & Recovery""";
      case 'work':
        return """07:00 AM Morning Routine & Planning
08:30 AM Clear Inbox & Top 3 Priority Tasks
09:30 AM Deep Work Block 1: Architecture & Development
12:30 PM Lunch & Fresh Air
01:30 PM Team Sync & Collaborative Meetings
03:30 PM Deep Work Block 2: Code Review & Bug Fixes
05:30 PM Wrap-up & Tomorrow Planning
06:30 PM Evening Workout / Gym
08:00 PM Dinner & Leisure
10:45 PM Sleep""";
      default:
        return """06:00 AM Wake Up & Meditation
06:30 AM Exercise & Stretching
07:30 AM Healthy Breakfast
09:00 AM High-Priority Focus Block
01:00 PM Nutritious Lunch
02:00 PM Secondary Project Work
06:00 PM Evening Walk & Recreation
08:00 PM Dinner & Family Time
10:30 PM Sleep""";
    }
  }
}
