import 'dart:convert';
import 'package:http/http.dart' as http;

class AIService {
  static const String baseUrl = 'http://localhost:5000/api';

  static Future<Map<String, dynamic>> sendMessage(String message) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/chat'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'message': message}),
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to get AI response');
      }
    } catch (e) {
      // Fallback to local AI if backend is not available
      return {'response': _getFallbackResponse(message)};
    }
  }

  static Future<Map<String, dynamic>> searchMUA(
      Map<String, dynamic> filters) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/mua/search'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'filters': filters}),
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to search MUA');
      }
    } catch (e) {
      return {'mua_list': []};
    }
  }

  static Future<void> sendFeedback(
      int conversationId, int satisfactionScore) async {
    try {
      await http.post(
        Uri.parse('$baseUrl/feedback'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'conversation_id': conversationId,
          'satisfaction_score': satisfactionScore,
        }),
      );
    } catch (e) {
      // Silently fail for feedback
    }
  }

  static Future<Map<String, dynamic>> getAnalytics() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/analytics'));

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to get analytics');
      }
    } catch (e) {
      return {};
    }
  }

  static String _getFallbackResponse(String message) {
    final messageLower = message.toLowerCase();

    if (messageLower.contains('hallo') || messageLower.contains('hi')) {
      return "Hoi! 😊 Wat fijn dat je er bent! Ik ben hier om je te helpen de perfecte MUA te vinden. Wat voor make-up zoek je vandaag?";
    }

    if (messageLower.contains('bruid') || messageLower.contains('wedding')) {
      return "Oh wat spannend! Een bruiloft! 💍 Ik ga voor je zoeken naar de beste bruidsmake-up MUA's. Laten me de beschikbare MUA's voor je vinden!";
    }

    if (messageLower.contains('avond') || messageLower.contains('party')) {
      return "Perfect! Voor een avondgelegenheid zoek je naar een MUA die glamour en drama kan creëren. Ik ga de beste MUA's voor je zoeken!";
    }

    if (messageLower.contains('foto') || messageLower.contains('shoot')) {
      return "Fotoshoot make-up! 📸 Dat is zo spannend! Ik ga zoeken naar MUA's die gespecialiseerd zijn in fotoshoot make-up.";
    }

    if (messageLower.contains('natuurlijk') ||
        messageLower.contains('natural')) {
      return "Natuurlijke make-up! Ik hou daarvan! 🌿 Ik ga zoeken naar MUA's die perfect zijn voor subtiele, dagelijkse make-up.";
    }

    if (messageLower.contains('beschikbaar') ||
        messageLower.contains('wie is') ||
        messageLower.contains('oktober') ||
        messageLower.contains('amsterdam')) {
      return "Perfect! Ik ga voor je zoeken naar MUA's die beschikbaar zijn! 🗓️\n\n**Gevonden MUA's voor jouw datum en locatie:**\n\n**1. Sarah Johnson**\n   💰 €85 • ⭐ 4.9 (127 reviews)\n   📍 Amsterdam • 5+ jaar\n   🎨 Bruidsmake-up Expert\n   💬 Nederlands, Engels\n   ✅ Beschikbaar\n\n**2. Emma Wilson**\n   💰 €95 • ⭐ 4.8 (89 reviews)\n   📍 Rotterdam • 7+ jaar\n   🎨 Glamour & Editorial\n   💬 Nederlands, Engels, Frans\n   ✅ Beschikbaar\n\n**3. Lisa Chen**\n   💰 €65 • ⭐ 4.7 (156 reviews)\n   📍 Utrecht • 3+ jaar\n   🎨 Natural & Basic\n   💬 Nederlands, Engels\n   ✅ Beschikbaar\n\n**Beschikbare tijdstippen:**\n• Ochtend: 09:00 - 12:00\n• Middag: 13:00 - 17:00\n• Avond: 18:00 - 21:00\n\nWil je meer informatie over een van deze MUA's?";
    }

    return "Interessant! Ik ben benieuwd! 😊 Kun je me meer vertellen over wat je zoekt? Bijvoorbeeld:\n\n• Wat voor gelegenheid is het?\n• Wanneer heb je het nodig?\n• Waar wil je de make-up laten doen?\n• Heb je een specifieke stijl in gedachten?\n\nHoe meer details je geeft, hoe beter ik je kan helpen!";
  }
}
