import 'dart:convert';
import 'package:http/http.dart' as http;

Future<String> sendMessageToBot(String message, String sessionId) async {
  final response = await http.post(
    Uri.parse('http://10.0.2.2:3000/sendMessage'),
    headers: {'Content-Type': 'application/json'},
    body: jsonEncode({'message': message, 'sessionId': sessionId}),
  );

  if (response.statusCode == 200) {
    final data = jsonDecode(response.body);
    return data['reply'];
  } else {
    return 'Erreur de communication avec le bot.';
  }
}
