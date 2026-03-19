import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {

  // ⚠️ changer si téléphone réel
  static const String baseUrl = "http://localhost:5000/api";

  // ===============================
  // SUPER ADMIN LOGIN
  // ===============================

  static Future loginSuperAdmin(String email, String password) async {

    final response = await http.post(
      Uri.parse("$baseUrl/super-admin/login"),
      headers: {
        "Content-Type": "application/json"
      },
      body: jsonEncode({
        "email": email,
        "password": password
      }),
    );

    return jsonDecode(response.body);
  }

  // ===============================
  // REGISTER USER
  // ===============================

  static Future registerUser(
    String nom,
    String prenom,
    String telephone,
    String password
  ) async {

    final response = await http.post(
      Uri.parse("$baseUrl/auth/register"),
      headers: {
        "Content-Type": "application/json"
      },
      body: jsonEncode({
        "nom": nom,
        "prenom": prenom,
        "telephone": telephone,
        "password": password
      }),
    );

    return jsonDecode(response.body);
  }

  // ===============================
  // LOGIN USER
  // ===============================

  static Future loginUser(
    String telephone,
    String password
  ) async {

    final response = await http.post(
      Uri.parse("$baseUrl/auth/login"),
      headers: {
        "Content-Type": "application/json"
      },
      body: jsonEncode({
        "telephone": telephone,
        "password": password
      }),
    );

    return jsonDecode(response.body);
  }

  // ===============================
  // PROFIL UTILISATEUR
  // ===============================

  static Future<Map<String, dynamic>> getProfile(String token) async {

    final response = await http.get(
      Uri.parse("$baseUrl/auth/me"),
      headers: {
        "Authorization": "Bearer $token"
      },
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Erreur profil: ${response.body}");
    }
  }

  // ===============================
  // MES GROUPES
  // ===============================

  static Future<List> getGroupes(String token) async {

    var url = Uri.parse("$baseUrl/groupes");

    var response = await http.get(
      url,
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token"
      },
    );

    var data = jsonDecode(response.body);

    // Si data est une Map, extraire la liste des groupes
    if (data is Map) {
      return data['groupes'] ?? [];
    }
    
    // Si data est déjà une liste, la retourner directement
    return List.from(data);
  }

  // ===============================
  // MES GROUPES (CORRIGÉ)
  // ===============================

  static Future<List> getMesGroupes(String token) async {

    var url = Uri.parse("$baseUrl/groupes/mes-groupes");

    var response = await http.get(
      url,
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token"
      },
    );

    print("Response status: ${response.statusCode}");
    print("Response body: ${response.body}");

    var data = jsonDecode(response.body);

    // Si data est une Map, extraire la liste des groupes
    if (data is Map) {
      return data['groupes'] ?? [];
    }
    
    // Si data est déjà une liste, la retourner directement
    return List.from(data);
  }

  // ===============================
  // RECHERCHER GROUPE
  // ===============================

  static Future searchGroup(
    String nom,
    String token
  ) async {

    final response = await http.get(
      Uri.parse("$baseUrl/groupes/search?nom=$nom"),
      headers: {
        "Authorization": "Bearer $token"
      },
    );

    return jsonDecode(response.body);
  }

  // ===============================
  // TOUS LES GROUPES PUBLICS
  // ===============================

  static Future<List> getAllPublicGroupes() async {

    var url = Uri.parse("$baseUrl/groupes/public");

    var response = await http.get(
      url,
      headers: {
        "Content-Type": "application/json",
      },
    );

    var data = jsonDecode(response.body);

    // Si data est une Map, extraire la liste des groupes
    if (data is Map) {
      return data['groupes'] ?? [];
    }
    
    // Si data est déjà une liste, la retourner directement
    return List.from(data);
  }

  // ===============================
  // VÉRIFIER CODE D'INVITATION
  // ===============================

  static Future verifyInviteCode(
    String inviteCode
  ) async {

    final response = await http.post(
      Uri.parse("$baseUrl/groupes/verify-code"),
      headers: {
        "Content-Type": "application/json",
      },
      body: jsonEncode({
        "inviteCode": inviteCode,
      }),
    );

    return jsonDecode(response.body);
  }

  // ===============================
  // RECHERCHER GROUPE PUBLIC
  // ===============================

  static Future searchPublicGroup(
    String nom
  ) async {

    final response = await http.get(
      Uri.parse("$baseUrl/groupes/search?nom=$nom"),
      headers: {
        "Content-Type": "application/json",
      },
    );

    return jsonDecode(response.body);
  }

  // ===============================
  // CREER GROUPE
  // ===============================

  static Future createGroup(
    String nom,
    int montantCotisation,
    int nombreMembres,
    String frequence,
    String token
  ) async {

    final response = await http.post(
      Uri.parse("$baseUrl/groupes"),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token"
      },
      body: jsonEncode({
        "nom": nom,
        "montantCotisation": montantCotisation,
        "nombreMembres": nombreMembres,
        "frequence": frequence
      }),
    );

    return jsonDecode(response.body);
  }

  // ===============================
  // REJOINDRE GROUPE
  // ===============================

  static Future joinGroup(String inviteCode, String phone) async {

    var url = Uri.parse("$baseUrl/groupes/rejoindre");

    var response = await http.post(
      url,
      headers: {
        "Content-Type": "application/json",
      },
      body: jsonEncode({
        "inviteCode": inviteCode,
        "telephone": phone
      })
    );

    return jsonDecode(response.body);
  }

  // ===============================
  // VOIR MEMBRES GROUPE
  // ===============================

  static Future getGroupMembers(
    String groupeId,
    String token
  ) async {

    final response = await http.get(
      Uri.parse("$baseUrl/groupes/$groupeId/membres"),
      headers: {
        "Authorization": "Bearer $token"
      },
    );

    return jsonDecode(response.body);
  }

  // ===============================
  // PAYER COTISATION
  // ===============================

  static Future payerCotisation(
    String membreId,
    double montant,
    String token
  ) async {

    final response = await http.post(
      Uri.parse("$baseUrl/cotisations/payer"),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token"
      },
      body: jsonEncode({
        "membreId": membreId,
        "montant": montant
      }),
    );

    return jsonDecode(response.body);
  }

  // ===============================
  // VERIFIER UTILISATEUR PAR TELEPHONE
  // ===============================

  static Future checkUserByPhone(String telephone) async {

    final response = await http.post(
      Uri.parse("$baseUrl/groupes/check-user"),
      headers: {
        "Content-Type": "application/json",
      },
      body: jsonEncode({
        "telephone": telephone
      }),
    );

    return jsonDecode(response.body);
  }

  // ===============================
  // DETAILS GROUPE
  // ===============================

  static Future getGroupeDetails(String groupeId, String token) async {

    final response = await http.get(
      Uri.parse("$baseUrl/groupes/$groupeId"),
      headers: {
        "Authorization": "Bearer $token"
      },
    );

    return jsonDecode(response.body);
  }

  // ===============================
  // PAIEMENTS GROUPE
  // ===============================

  static Future getGroupePayments(String groupeId, String token) async {

    final response = await http.get(
      Uri.parse("$baseUrl/groupes/$groupeId/paiements"),
      headers: {
        "Authorization": "Bearer $token"
      },
    );

    var data = jsonDecode(response.body);

    // Gérer le cas où data est une Map ou une List
    if (data is Map) {
      return data['paiements'] ?? data['members'] ?? data['membres'] ?? [];
    }
    
    // Si data est déjà une liste, la retourner directement
    return List.from(data);
  }
}