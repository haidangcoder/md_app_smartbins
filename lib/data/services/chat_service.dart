// import 'dart:convert';
// import 'package:http/http.dart' as http;

// class ChatService {
//   static const String apiKey = 'AIzaSyCWuBlX-zgY4TzNC3ZdOJfn1jkYUGXANo8';
//   static const String endpoint =
//       'https://generativelanguage.googleapis.com/v1/models/gemini-1.5-flash:generateContent';


//   static Future<String> getChatResponse(String message) async {
//     final response = await http.post(
//       Uri.parse('$endpoint?key=$apiKey'),
//       headers: {'Content-Type': 'application/json'},
//       body: jsonEncode({
//         "contents": [
//           {
//             "parts": [
//               {"text": message}
//             ]
//           }
//         ]
//       })
//     );

//     if (response.statusCode == 200) {
//       final data = jsonDecode(response.body);
//       return data["candidates"][0]["content"]["parts"][0]["text"];
//     } else {
//       throw Exception('Failed to fetch chatbot reply: ${response.body}');
//     }
//   }
// }
import 'dart:convert';
import 'package:http/http.dart' as http;

class ChatService {
  static const String apiKey = 'AIzaSyCWuBlX-zgY4TzNC3ZdOJfn1jkYUGXANo8';

  // ✅ Dùng đúng endpoint cho Gemini 1.5 Flash
  static const String endpoint =
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent';

  static Future<String> getChatResponse(String message) async {
    try {
      final response = await http.post(
        Uri.parse('$endpoint?key=$apiKey'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          "contents": [
            {
              "parts": [
                {"text": message}
              ]
            }
          ]
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data["candidates"][0]["content"]["parts"][0]["text"];
      } else {
        // ✅ In chi tiết lỗi để dễ debug
        throw Exception(
            'API error ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      throw Exception('Lỗi khi gọi Gemini API: $e');
    }
  }
}
