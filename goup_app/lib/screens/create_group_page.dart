import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/api_service.dart';

class CreateGroupPage extends StatefulWidget {

  final String token;

  const CreateGroupPage({super.key, required this.token});

  @override
  State<CreateGroupPage> createState() => _CreateGroupPageState();
}

class _CreateGroupPageState extends State<CreateGroupPage> {

  TextEditingController nomController = TextEditingController();
  TextEditingController montantController = TextEditingController();
  TextEditingController membresController = TextEditingController();

  String frequence = "mensuel";
  bool loading = false;

  // Couleurs principales
  final Color primaryColor = Color(0xFFec6816);
  final Color darkColor = Color(0xFF1e2240);
  final Color darkerColor = Color(0xFF1b1a24);
  final Color whiteColor = Colors.white;

  Future creerGroupe() async {

    if (nomController.text.isEmpty || montantController.text.isEmpty || 
        membresController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Veuillez remplir tous les champs")),
      );
      return;
    }

    setState(() {
      loading = true;
    });

    try {
      final data = await ApiService.createGroup(
        nomController.text,
        int.parse(montantController.text),
        int.parse(membresController.text),
        frequence,
        widget.token
      );

      setState(() {
        loading = false;
      });

      if(data["message"] != null){
        String code = data["groupe"]["inviteCode"];

        showDialog(
          context: context,
          builder: (_) => AlertDialog(
            title: Text(
              "Groupe créé ",
              style: GoogleFonts.poppins(
                color: primaryColor,
                fontWeight: FontWeight.w600,
              ),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  "Votre groupe a été créé avec succès !",
                  style: GoogleFonts.poppins(),
                ),
                SizedBox(height: 16),
                Container(
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: primaryColor),
                  ),
                  child: Column(
                    children: [
                      Text(
                        "Code d'invitation",
                        style: GoogleFonts.poppins(
                          color: primaryColor,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        code,
                        style: GoogleFonts.poppins(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: primaryColor,
                          letterSpacing: 2,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context); // Fermer dialog
                  Navigator.pop(context); // Retour au profil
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
          content: Text("Erreur lors de la création du groupe"),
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
                "Créer un groupe",
                style: GoogleFonts.poppins(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: whiteColor,
                ),
              ),

              SizedBox(height: 8),

              Text(
                "Configurez votre tontine",
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  color: whiteColor.withOpacity(0.7),
                ),
              ),

              SizedBox(height: 40),

              // Formulaire de création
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

                    // Champ nom
                    TextField(
                      controller: nomController,
                      style: GoogleFonts.poppins(
                        color: whiteColor,
                        fontSize: 16,
                      ),
                      decoration: InputDecoration(
                        labelText: "Nom du groupe",
                        labelStyle: GoogleFonts.poppins(
                          color: whiteColor.withOpacity(0.7),
                        ),
                        prefixIcon: Icon(
                          Icons.group,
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

                    // Champ montant
                    TextField(
                      controller: montantController,
                      keyboardType: TextInputType.number,
                      style: GoogleFonts.poppins(
                        color: whiteColor,
                        fontSize: 16,
                      ),
                      decoration: InputDecoration(
                        labelText: "Montant de cotisation (FCFA)",
                        labelStyle: GoogleFonts.poppins(
                          color: whiteColor.withOpacity(0.7),
                        ),
                        prefixIcon: Icon(
                          Icons.attach_money,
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

                    // Champ nombre de membres
                    TextField(
                      controller: membresController,
                      keyboardType: TextInputType.number,
                      style: GoogleFonts.poppins(
                        color: whiteColor,
                        fontSize: 16,
                      ),
                      decoration: InputDecoration(
                        labelText: "Nombre de membres",
                        labelStyle: GoogleFonts.poppins(
                          color: whiteColor.withOpacity(0.7),
                        ),
                        prefixIcon: Icon(
                          Icons.people,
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

                    // Champ fréquence
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: whiteColor.withOpacity(0.2),
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: frequence,
                          style: GoogleFonts.poppins(
                            color: whiteColor,
                            fontSize: 16,
                          ),
                          dropdownColor: darkColor,
                          icon: Icon(
                            Icons.arrow_drop_down,
                            color: primaryColor,
                          ),
                          items: [
                            DropdownMenuItem(
                              value: "journalier",
                              child: Text(
                                "Journalier",
                                style: GoogleFonts.poppins(color: whiteColor),
                              ),
                            ),
                            DropdownMenuItem(
                              value: "hebdomadaire",
                              child: Text(
                                "Hebdomadaire",
                                style: GoogleFonts.poppins(color: whiteColor),
                              ),
                            ),
                            DropdownMenuItem(
                              value: "mensuel",
                              child: Text(
                                "Mensuel",
                                style: GoogleFonts.poppins(color: whiteColor),
                              ),
                            ),
                            DropdownMenuItem(
                              value: "trimestriel",
                              child: Text(
                                "Trimestriel",
                                style: GoogleFonts.poppins(color: whiteColor),
                              ),
                            ),
                            DropdownMenuItem(
                              value: "annuel",
                              child: Text(
                                "Annuel",
                                style: GoogleFonts.poppins(color: whiteColor),
                              ),
                            ),
                          ],
                          onChanged: (value) {
                            setState(() {
                              frequence = value!;
                            });
                          },
                        ),
                      ),
                    ),

                    SizedBox(height: 30),

                    // Bouton de création
                    Container(
                      width: double.infinity,
                      height: 56,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [primaryColor, primaryColor.withOpacity(0.8)],
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                        ),
                        borderRadius: BorderRadius.circular(28),
                        boxShadow: [
                          BoxShadow(
                            color: primaryColor.withOpacity(0.3),
                            blurRadius: 15,
                            offset: Offset(0, 5),
                          ),
                        ],
                      ),
                      child: ElevatedButton(
                        onPressed: loading ? null : creerGroupe,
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
                                    "Création en cours...",
                                    style: GoogleFonts.poppins(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: whiteColor,
                                    ),
                                  ),
                                ],
                              )
                            : Text(
                                "Créer le groupe",
                                style: GoogleFonts.poppins(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: whiteColor,
                                ),
                              ),
                      ),
                    ),
                  ],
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
                    "Retour au profil",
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
      ),
    );
  }
}