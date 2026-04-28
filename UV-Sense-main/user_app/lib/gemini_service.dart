import 'package:google_generative_ai/google_generative_ai.dart';

class GeminiService {
  static const String _apiKey = 'AIzaSyDzu1B1YTOEdes4TLxCfn6_b2vEz-hFy9M';

  static Future<String> getSkinCareAdvice(
      double uvIndex, String? skinType) async {
    try {
      final model =
          GenerativeModel(model: 'gemini-2.5-flash-lite', apiKey: _apiKey);

      final prompt = """
UV Index: $uvIndex
Skin Type: ${skinType ?? 'Normal'}

Return response STRICTLY in this format:

TIPS:
- tip 1
- tip 2
- tip 3

PRODUCTS:
- product 1
- product 2
- product 3

COLORS:
- color 1
- color 2
- color 3

Keep it premium and short.
""";

      final response =
          await model.generateContent([Content.text(prompt)]);

      return response.text ??
          "• Apply SPF 50 sunscreen\n• Stay hydrated\n• Wear light-colored breathable clothes";
    } catch (e) {
      return "• Use SPF 50 sunscreen\n• Avoid direct sun\n• Wear light cotton clothes (white, beige)";
    }
  }
}