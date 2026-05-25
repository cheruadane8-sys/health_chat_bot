import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/message.dart';

class AIService {
  // The endpoint provided by Gradio
  static const String _url =
      'https://therealbereket-multilingual-health-chatbot.hf.space/gradio_api/call/chat';

  Future<String> getChatResponse(String message, List<Message> history) async {
    try {
      // 1. Submit the request to the Gradio queue
      final response = await http.post(
        Uri.parse(_url),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          "data": [
            message,
            [], // This represents the 'history' state in Gradio (usually an empty list if not handled server-side)
          ]
        }),
      );

      if (response.statusCode == 200) {
        final eventData = json.decode(response.body);
        final String eventId = eventData['event_id'];

        // 2. Poll the status to get the result
        // For Gradio 'call' endpoints, we check the event ID result
        return await _pollGradioResult(eventId);
      } else {
        return "Server error: ${response.statusCode}";
      }
    } catch (e) {
      return "Connection failed. Ensure the Hugging Face space is active.";
    }
  }

  Future<String> _pollGradioResult(String eventId) async {
    final String statusUrl =
        'https://therealbereket-multilingual-health-chatbot.hf.space/gradio_api/call/chat/$eventId';

    // We poll until we get a 'complete' or 'data' event
    // In a production app, you'd want a loop or a stream here
    final response = await http.get(Uri.parse(statusUrl));

    if (response.statusCode == 200) {
      // Gradio returns server-sent events (SSE).
      // This logic extracts the message from the "data" event line.
      final lines = response.body.split('\n');
      for (var line in lines) {
        if (line.startsWith('data: ')) {
          final jsonData = json.decode(line.substring(6));
          // Return the first element of the output data array
          return jsonData[0].toString();
        }
      }
    }
    return "No response from chatbot.";
  }
}
