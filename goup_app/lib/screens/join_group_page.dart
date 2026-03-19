import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/api_service.dart';
import 'login_page.dart';

class JoinGroupPage extends StatefulWidget {
  final Map groupe;
  final String? token; // Token optionnel pour utilisateurs déjà connectés

  JoinGroupPage({
    required this.groupe,
    this.token,
  });

  @override
  _JoinGroupPageState createState() => _JoinGroupPageState();
}

class _JoinGroupPageState extends State<JoinGroupPage> {
  TextEditingController phoneController = TextEditingController();
  TextEditingController inviteCodeController = TextEditingController();
  bool loading = false;
  bool codeValid = false;
  Map currentUser = {}; // Pour stocker les infos de l'utilisateur connecté

  // Couleurs principales
  final Color primaryColor = Color(0xFFec6816);
  final Color darkColor = Color(0xFF1e2240);
  final Color darkerColor = Color(0xFF1b1a24);
  final Color whiteColor = Colors.white;

  @override
  void initState() {
    super.initState();
    
    // Si l'utilisateur est déjà connecté, charger ses infos
    if (widget.token != null) {
      _loadCurrentUser();
    }
  }

  // Charger les infos de l'utilisateur connecté
  _loadCurrentUser() async {
    try {
      var userData = await ApiService.getProfile(widget.token!);
      setState(() {
        currentUser = userData ?? {};
        phoneController.text = currentUser["telephone"] ?? "";
      });
    } catch (e) {
      print("Erreur chargement utilisateur: $e");
    }
  }

  // Vérifier si le code d'invitation est valide
  Future<void> verifyInviteCode() async {
    if (inviteCodeController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Veuillez entrer un code d'invitation"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      loading = true;
    });

    try {
      // Utiliser la nouvelle méthode pour vérifier le code d'invitation
      var response = await ApiService.verifyInviteCode(inviteCodeController.text.trim());
      
      print("Réponse vérification code: $response");
      
      setState(() {
        loading = false;
        // Vérifier si la réponse contient un groupe valide
        codeValid = response['groupe'] != null || response['valid'] == true;
      });

      if (codeValid) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Code d'invitation valide !"),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Code d'invitation invalide"),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      print("Erreur vérification code: $e");
      setState(() {
        loading = false;
        codeValid = false;
      });
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Erreur lors de la vérification du code"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // Rejoindre le groupe
  joinGroup() async {
    if (phoneController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Veuillez entrer votre numéro de téléphone"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (inviteCodeController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Veuillez entrer un code d'invitation"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (!codeValid) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Veuillez vérifier le code d'invitation"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      loading = true;
    });

    try {
      // Utiliser le code d'invitation vérifié
      var result = await ApiService.joinGroup(
        inviteCodeController.text.trim(),
        phoneController.text.trim(),
      );

      setState(() {
        loading = false;
      });

      if (result["message"] != null) {
        showDialog(
          context: context,
          builder: (_) => AlertDialog(
            title: Text(
              "Succès !",
              style: GoogleFonts.poppins(
                color: primaryColor,
                fontWeight: FontWeight.w600,
              ),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.check_circle,
                  color: Colors.green,
                  size: 60,
                ),
                SizedBox(height: 16),
                Text(
                  "Vous avez rejoint le groupe avec succès !",
                  style: GoogleFonts.poppins(),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context); // Fermer dialog
                  Navigator.pop(context); // Retour à la page précédente
                },
                child: Text(
                  "OK",
                  style: GoogleFonts.poppins(
                    color: primaryColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      setState(() {
        loading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Erreur lors du rejoindrement du groupe"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: darkerColor,
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Column(
            children: [
              SizedBox(height: 40),

              // Logo
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: whiteColor,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: primaryColor.withOpacity(0.3),
                      blurRadius: 15,
                      offset: Offset(0, 5),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Image.asset(
                    'assets/logo.png',
                    width: 50,
                    height: 50,
                    fit: BoxFit.contain,
                  ),
                ),
              ),

              SizedBox(height: 30),

              Text(
                "Rejoindre un groupe",
                style: GoogleFonts.poppins(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: whiteColor,
                ),
              ),

              SizedBox(height: 8),

              Text(
                "Entrez votre numéro de téléphone et le code d'invitation",
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  color: whiteColor.withOpacity(0.7),
                ),
              ),

              SizedBox(height: 40),

              // Formulaire
              Container(
                padding: EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: darkColor,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: whiteColor.withOpacity(0.1),
                    width: 1,
                  ),
                ),
                child: Column(
                  children: [
                    // Champ téléphone
                    TextField(
                      controller: phoneController,
                      keyboardType: TextInputType.phone,
                      style: GoogleFonts.poppins(
                        color: whiteColor,
                        fontSize: 16,
                      ),
                      decoration: InputDecoration(
                        labelText: "Votre numéro de téléphone",
                        labelStyle: GoogleFonts.poppins(
                          color: whiteColor.withOpacity(0.7),
                        ),
                        prefixIcon: Icon(
                          Icons.phone,
                          color: primaryColor,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: whiteColor.withOpacity(0.2),
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: whiteColor.withOpacity(0.2),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: primaryColor,
                            width: 2,
                          ),
                        ),
                      ),
                    ),

                    SizedBox(height: 20),

                    // Champ code d'invitation
                    TextField(
                      controller: inviteCodeController,
                      style: GoogleFonts.poppins(
                        color: whiteColor,
                        fontSize: 16,
                      ),
                      decoration: InputDecoration(
                        labelText: "Code d'invitation",
                        labelStyle: GoogleFonts.poppins(
                          color: whiteColor.withOpacity(0.7),
                        ),
                        prefixIcon: Icon(
                          Icons.vpn_key,
                          color: primaryColor,
                        ),
                        suffixIcon: codeValid
                            ? Icon(
                                Icons.check_circle,
                                color: Colors.green,
                                size: 20,
                              )
                            : null,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: codeValid ? Colors.green : whiteColor.withOpacity(0.2),
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: codeValid ? Colors.green : whiteColor.withOpacity(0.2),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: codeValid ? Colors.green : primaryColor,
                            width: 2,
                          ),
                        ),
                      ),
                    ),

                    SizedBox(height: 20),

                    // Bouton vérifier le code
                    Container(
                      width: double.infinity,
                      height: 50,
                      decoration: BoxDecoration(
                        color: codeValid 
                            ? Colors.green.withOpacity(0.1)
                            : primaryColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: codeValid 
                              ? Colors.green.withOpacity(0.3)
                              : primaryColor.withOpacity(0.3),
                        ),
                      ),
                      child: TextButton(
                        onPressed: loading ? null : verifyInviteCode,
                        child: loading
                            ? Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
                                    ),
                                  ),
                                  SizedBox(width: 12),
                                  Text(
                                    "Vérification...",
                                    style: GoogleFonts.poppins(
                                      color: primaryColor,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              )
                            : Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    codeValid ? Icons.check_circle : Icons.search,
                                    color: codeValid ? Colors.green : primaryColor,
                                    size: 20,
                                  ),
                                  SizedBox(width: 12),
                                  Text(
                                    codeValid ? "Code validé" : "Vérifier le code",
                                    style: GoogleFonts.poppins(
                                      color: codeValid ? Colors.green : primaryColor,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 16,
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),

                    SizedBox(height: 20),

                    // Message pour utilisateur connecté
                    if (widget.token != null) ...[
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: primaryColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: primaryColor.withOpacity(0.3),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.info,
                              color: primaryColor,
                              size: 20,
                            ),
                            SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                "Connecté en tant que ${currentUser["prenom"] ?? ""} ${currentUser["nom"] ?? ""}",
                                style: GoogleFonts.poppins(
                                  color: primaryColor,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: 20),
                    ],

                    // Bouton rejoindre
                    Container(
                      width: double.infinity,
                      height: 56,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: codeValid 
                              ? [Colors.green, Colors.green.withOpacity(0.8)]
                              : [primaryColor, primaryColor.withOpacity(0.8)],
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                        ),
                        borderRadius: BorderRadius.circular(28),
                        boxShadow: [
                          BoxShadow(
                            color: (codeValid ? Colors.green : primaryColor).withOpacity(0.3),
                            blurRadius: 15,
                            offset: Offset(0, 5),
                          ),
                        ],
                      ),
                      child: ElevatedButton(
                        onPressed: (loading || !codeValid) ? null : joinGroup,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(28),
                          ),
                        ),
                        child: loading
                            ? Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(whiteColor),
                                    ),
                                  ),
                                  SizedBox(width: 12),
                                  Text(
                                    "Adhésion en cours...",
                                    style: GoogleFonts.poppins(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: whiteColor,
                                    ),
                                  ),
                                ],
                              )
                            : Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.group_add,
                                    color: whiteColor,
                                    size: 20,
                                  ),
                                  SizedBox(width: 12),
                                  Text(
                                    "Rejoindre le groupe",
                                    style: GoogleFonts.poppins(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: whiteColor,
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),

                    SizedBox(height: 30),

                    // Lien retour
                    Container(
                      width: double.infinity,
                      height: 50,
                      decoration: BoxDecoration(
                        color: darkColor,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: whiteColor.withOpacity(0.1),
                          width: 1,
                        ),
                      ),
                      child: TextButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        child: Text(
                          "Retour",
                          style: GoogleFonts.poppins(
                            color: primaryColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
