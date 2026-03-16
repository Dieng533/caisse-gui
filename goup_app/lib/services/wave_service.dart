import 'dart:convert';
import 'package:http/http.dart' as http;

class WaveService {
  static const String baseUrl = "http://localhost:5000/api/wave";

  // Initier un paiement Wave
  static Future<Map<String, dynamic>> initierPaiement(
    String groupeId,
    double montant,
    String token,
  ) async {
    final response = await http.post(
      Uri.parse("$baseUrl/paiement/initier"),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token"
      },
      body: jsonEncode({
        "groupeId": groupeId,
        "montant": montant,
      }),
    );

    return jsonDecode(response.body);
  }

  // Vérifier le statut d'un paiement
  static Future<Map<String, dynamic>> verifierStatutPaiement(
    String contributionId,
    String token,
  ) async {
    final response = await http.get(
      Uri.parse("$baseUrl/statut/$contributionId"),
      headers: {
        "Authorization": "Bearer $token"
      },
    );

    return jsonDecode(response.body);
  }

  // Obtenir les contributions d'un membre
  static Future<List<dynamic>> getMesContributions(
    String groupeId,
    String token,
  ) async {
    final response = await http.get(
      Uri.parse("$baseUrl/contributions/$groupeId"),
      headers: {
        "Authorization": "Bearer $token"
      },
    );

    return jsonDecode(response.body);
  }
}
