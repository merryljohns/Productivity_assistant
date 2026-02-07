import 'dart:convert';
import 'package:http/http.dart' as http;

class QuoteService {
  //static-> can be called without creating object
  static Future<String> fetchQuote() async {
    try {
      final response = await http.get(
        Uri.parse(
          "https://corsproxy.io/?https://zenquotes.io/api/random&cb=${DateTime.now().millisecondsSinceEpoch}", //cb-cache buster. datetime... generates a unique number bcz its a different url it fetches a fresh quote from zenquotes instead of returning a cached one
        ),
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data[0]['q']; //quote text
      } else {
        return throw Exception("failed to load quote");
      }
    } catch (e) {
      print(e);
      return "One task at a time 💪";
    }
  }
}
