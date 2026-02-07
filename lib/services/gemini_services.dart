import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:google_generative_ai/google_generative_ai.dart';

class GeminiService {
  static const String _apiKey = "AIzaSyCEVhWVeuOtbO9rzTh7BIvD8zAcUT6qQ5Q";
  static final GenerativeModel _model = GenerativeModel(
    model: 'gemini-2.5-flash',
    apiKey: _apiKey,
  );

  static Future<String> sendMessage(String message) async {
    if (message.trim().isEmpty) {
      return "Say something first 🙂";
    }

    try {
      //print("Sending to Gemini: $message");

      final response = await _model.generateContent([Content.text(message)]);

      // print("Gemini raw response: ${response.text}");

      return response.text ?? "No response from Gemini";
    } catch (e) {
      print("Gemini exception: $e");
      return "Gemini error: $e";
    }
  }
}
