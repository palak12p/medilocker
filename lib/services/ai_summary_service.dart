import 'dart:convert';

import 'package:http/http.dart' as http;

import '../utils/app_constants.dart';

class AiSummaryService {
  AiSummaryService._();

  static final AiSummaryService instance = AiSummaryService._();

  Future<String> summarizeReport(String reportText) async {
    final sanitizedText = reportText.trim();
    if (sanitizedText.isEmpty) {
      return 'No readable text was found in this report yet.';
    }

    if (AppConstants.aiApiKey.isEmpty) {
      return _fallbackSummary(sanitizedText);
    }

    if (AppConstants.aiProvider.toLowerCase() == 'openai') {
      return _summarizeWithOpenAi(sanitizedText);
    }

    return _summarizeWithGemini(sanitizedText);
  }

  Future<String> _summarizeWithGemini(String reportText) async {
    final uri = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/${AppConstants.aiModel}:generateContent?key=${AppConstants.aiApiKey}',
    );

    final response = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'contents': [
          {
            'parts': [
              {
                'text':
                    'Explain this medical report in simple, patient-friendly language. Keep it under 120 words, use bullet-style short sentences, and add a note that the summary is not a diagnosis.\n\n$reportText',
              },
            ],
          },
        ],
      }),
    );

    if (response.statusCode >= 400) {
      return _fallbackSummary(reportText);
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final candidates = data['candidates'] as List<dynamic>? ?? [];
    final content = candidates.firstOrNull?['content'] as Map<String, dynamic>?;
    final parts = content?['parts'] as List<dynamic>? ?? [];
    final summary = parts.firstOrNull?['text'] as String?;
    return summary?.trim().isNotEmpty == true
        ? summary!.trim()
        : _fallbackSummary(reportText);
  }

  Future<String> _summarizeWithOpenAi(String reportText) async {
    final uri = Uri.parse('https://api.openai.com/v1/chat/completions');
    final response = await http.post(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer ${AppConstants.aiApiKey}',
      },
      body: jsonEncode({
        'model': AppConstants.aiModel,
        'messages': [
          {
            'role': 'system',
            'content':
                'You simplify medical reports for patients. Never diagnose. Keep summaries under 120 words.',
          },
          {
            'role': 'user',
            'content':
                'Summarize this report in plain language:\n\n$reportText',
          },
        ],
      }),
    );

    if (response.statusCode >= 400) {
      return _fallbackSummary(reportText);
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final choices = data['choices'] as List<dynamic>? ?? [];
    final message = choices.firstOrNull?['message'] as Map<String, dynamic>?;
    final content = message?['content'] as String?;
    return content?.trim().isNotEmpty == true
        ? content!.trim()
        : _fallbackSummary(reportText);
  }

  String _fallbackSummary(String reportText) {
    final cleanText = reportText
        .replaceAll('\n', ' ')
        .replaceAll(RegExp(r'\s+'), ' ');
    final preview = cleanText.length > 220
        ? '${cleanText.substring(0, 220)}...'
        : cleanText;
    return 'Quick summary: $preview\n\nThis auto-summary is a first-pass explanation and not a diagnosis. Please confirm important details with your doctor.';
  }
}

extension _SafeFirst on List<dynamic> {
  dynamic get firstOrNull => isEmpty ? null : first;
}
