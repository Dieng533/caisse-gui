import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../services/api_service.dart';
import 'create_group_page.dart';
import 'search_group_page.dart';
import 'login_page.dart';
import 'my_groups_page.dart';
import 'payment_page.dart';

class ProfilePage extends StatefulWidget {
  final String token;

  ProfilePage({required this.token});

  @override
  _ProfilePageState createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  Map user = {};
  List groupes = [];
  bool loading = true;
  File? _profileImage;
  final ImagePicker _imagePicker = ImagePicker();

  // Couleurs principales
  final Color primaryColor = Color(0xFFec6816);
  final Color darkColor = Color(0xFF1e2240);
  final Color darkerColor = Color(0xFF1b1a24);
  final Color whiteColor = Colors.white;
  final Color successColor = Color(0xFF4CAF50);
  final Color warningColor = Color(0xFFFF9800);

  @override
  void initState() {
    super.initState();
    loadData();
  }

  loadData() async {
    try {
      var userData = await ApiService.getProfile(widget.token);
      var groupesData = await ApiService.getMesGroupes(widget.token);

      setState(() {
        user = userData ?? {};
        groupes = groupesData ?? [];
        loading = false;
      });
    } catch (e) {
      print(e);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("Erreur chargement profil")));
      setState(() {
        loading = false;
      });
    }
  }

  logout() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => LoginPage()),
      (route) => false,
    );
  }

  // Méthodes pour la photo de profil
  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? pickedFile = await _imagePicker.pickImage(
        source: source,
        maxWidth: 300,
        maxHeight: 300,
        imageQuality: 85,
      );

      if (pickedFile != null) {
        setState(() {
          _profileImage = File(pickedFile.path);
        });
        
        // Envoyer la photo au serveur
        await _uploadProfileImage(pickedFile);
      }
    } catch (e) {
      print("Erreur picking image: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Erreur lors de la sélection de la photo"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _uploadProfileImage(XFile imageFile) async {
    try {
      // TODO: Implémenter l'upload vers le backend
      // Pour l'instant, on simule le succès
      await Future.delayed(Duration(seconds: 1));
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Photo de profil mise à jour avec succès!"),
          backgroundColor: successColor,
        ),
      );
    } catch (e) {
      print("Erreur upload image: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Erreur lors de la mise à jour de la photo"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _showImagePickerOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: darkColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        return Container(
          padding: EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "Choisir une photo de profil",
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: whiteColor,
                ),
              ),
              SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildImagePickerOption(
                    icon: Icons.camera_alt,
                    label: "Appareil photo",
                    onTap: () {
                      Navigator.of(context).pop();
                      _pickImage(ImageSource.camera);
                    },
                  ),
                  _buildImagePickerOption(
                    icon: Icons.photo_library,
                    label: "Galerie",
                    onTap: () {
                      Navigator.of(context).pop();
                      _pickImage(ImageSource.gallery);
                    },
                  ),
                ],
              ),
              SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  Widget _buildImagePickerOption({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),
      child: Container(
        padding: EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: primaryColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: primaryColor.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: primaryColor,
              size: 40,
            ),
            SizedBox(height: 8),
            Text(
              label,
              style: GoogleFonts.poppins(
                color: primaryColor,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: darkerColor,
      appBar: AppBar(
        title: Text(
          "Mon Profil",
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            color: whiteColor,
          ),
        ),
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: whiteColor,
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(Icons.logout, color: whiteColor),
            onPressed: logout,
          ),
        ],
      ),
      body: loading
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
                  ),
                  SizedBox(height: 16),
                  Text(
                    "Chargement de votre profil...",
                    style: GoogleFonts.poppins(
                      color: whiteColor.withOpacity(0.7),
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            )
          : RefreshIndicator(
              onRefresh: () async {
                await loadData();
              },
              color: primaryColor,
              child: SingleChildScrollView(
                padding: EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Carte profil utilisateur
                    Container(
                      padding: EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [primaryColor, primaryColor.withOpacity(0.8)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 10,
                            offset: Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              GestureDetector(
                                onTap: _showImagePickerOptions,
                                child: Container(
                                  width: 80,
                                  height: 80,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(color: whiteColor, width: 3),
                                  ),
                                  child: ClipOval(
                                    child: _profileImage != null
                                        ? Image.file(
                                            _profileImage!,
                                            width: 80,
                                            height: 80,
                                            fit: BoxFit.cover,
                                          )
                                        : Container(
                                            width: 80,
                                            height: 80,
                                            decoration: BoxDecoration(
                                              gradient: LinearGradient(
                                                colors: [primaryColor.withOpacity(0.3), primaryColor.withOpacity(0.1)],
                                                begin: Alignment.topLeft,
                                                end: Alignment.bottomRight,
                                              ),
                                            ),
                                            child: Icon(
                                              Icons.person,
                                              size: 40,
                                              color: whiteColor,
                                            ),
                                          ),
                                  ),
                                ),
                              ),
                              SizedBox(width: 20),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "${user["prenom"] ?? ''} ${user["nom"] ?? ''}",
                                      style: GoogleFonts.poppins(
                                        fontSize: 24,
                                        fontWeight: FontWeight.w700,
                                        color: whiteColor,
                                      ),
                                    ),
                                    SizedBox(height: 8),
                                    Text(
                                      user["telephone"] ?? "",
                                      style: GoogleFonts.poppins(
                                        fontSize: 16,
                                        color: whiteColor.withOpacity(0.8),
                                      ),
                                    ),
                                    SizedBox(height: 4),
                                    Container(
                                      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                      decoration: BoxDecoration(
                                        color: _getRoleColor(),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Text(
                                        _getRoleText(),
                                        style: GoogleFonts.poppins(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: whiteColor,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 30),

                    // Bouton de paiement rapide
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: darkColor,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: primaryColor.withOpacity(0.3), width: 1),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.payment,
                                color: primaryColor,
                                size: 24,
                              ),
                              SizedBox(width: 12),
                              Text(
                                "Paiement Rapide",
                                style: GoogleFonts.poppins(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                  color: whiteColor,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 12),
                          Text(
                            "Contactez le super admin pour payer votre cotisation",
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              color: whiteColor.withOpacity(0.7),
                            ),
                          ),
                          SizedBox(height: 16),
                          Container(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              icon: Icon(Icons.phone, size: 20),
                              label: Text(
                                "Appeler: 775335720",
                                style: GoogleFonts.poppins(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: primaryColor,
                                foregroundColor: whiteColor,
                                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(15),
                                ),
                                elevation: 5,
                              ),
                              onPressed: () {
                                _showPaymentDialog();
                              },
                            ),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 30),

                    // Actions rapides
                    Row(
                      children: [
                        Expanded(
                          child: _buildQuickAction(
                            icon: Icons.add_circle,
                            label: "Créer un groupe",
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => CreateGroupPage(token: widget.token),
                                ),
                              ).then((_) => loadData());
                            },
                          ),
                        ),
                        SizedBox(width: 15),
                        Expanded(
                          child: _buildQuickAction(
                            icon: Icons.group_add,
                            label: "Rejoindre un groupe",
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => SearchGroupPage(token: widget.token),
                                ),
                              ).then((_) => loadData());
                            },
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: 30),

                    // Section groupes
                    Row(
                      children: [
                        Icon(
                          Icons.groups,
                          color: primaryColor,
                          size: 24,
                        ),
                        SizedBox(width: 12),
                        Text(
                          "Mes Groupes",
                          style: GoogleFonts.poppins(
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                            color: whiteColor,
                          ),
                        ),
                        Spacer(),
                        TextButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => MyGroupsPage(token: widget.token),
                              ),
                            );
                          },
                          icon: Icon(Icons.visibility, color: primaryColor),
                          label: Text(
                            "Voir tout",
                            style: GoogleFonts.poppins(
                              color: primaryColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: 20),

                    // Liste des groupes
                    groupes.isEmpty
                        ? Container(
                            width: double.infinity,
                            padding: EdgeInsets.all(40),
                            decoration: BoxDecoration(
                              color: darkColor,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: whiteColor.withOpacity(0.1)),
                            ),
                            child: Column(
                              children: [
                                Icon(
                                  Icons.group_off,
                                  size: 60,
                                  color: whiteColor.withOpacity(0.5),
                                ),
                                SizedBox(height: 16),
                                Text(
                                  "Vous n'avez rejoint aucun groupe",
                                  style: GoogleFonts.poppins(
                                    fontSize: 16,
                                    color: whiteColor.withOpacity(0.7),
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                SizedBox(height: 16),
                                ElevatedButton.icon(
                                  icon: Icon(Icons.search),
                                  label: Text("Rechercher des groupes"),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: primaryColor,
                                    foregroundColor: whiteColor,
                                  ),
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => SearchGroupPage(),
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                          )
                        : ListView.builder(
                            shrinkWrap: true,
                            physics: NeverScrollableScrollPhysics(),
                            itemCount: groupes.length,
                            itemBuilder: (context, index) {
                              var groupe = groupes[index] ?? {};

                              return Container(
                                margin: EdgeInsets.only(bottom: 15),
                                decoration: BoxDecoration(
                                  color: darkColor,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: whiteColor.withOpacity(0.1)),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.05),
                                      blurRadius: 8,
                                      offset: Offset(0, 3),
                                    ),
                                  ],
                                ),
                                child: Material(
                                  color: Colors.transparent,
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(20),
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => MyGroupsPage(token: widget.token),
                                        ),
                                      );
                                    },
                                    child: Padding(
                                      padding: EdgeInsets.all(20),
                                      child: Row(
                                        children: [
                                          Container(
                                            width: 50,
                                            height: 50,
                                            decoration: BoxDecoration(
                                              gradient: LinearGradient(
                                                colors: [primaryColor, primaryColor.withOpacity(0.7)],
                                              ),
                                              borderRadius: BorderRadius.circular(25),
                                            ),
                                            child: Icon(
                                              Icons.groups,
                                              color: whiteColor,
                                              size: 24,
                                            ),
                                          ),
                                          SizedBox(width: 16),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  groupe["nom"] ?? "Nom indisponible",
                                                  style: GoogleFonts.poppins(
                                                    fontWeight: FontWeight.w600,
                                                    fontSize: 16,
                                                    color: whiteColor,
                                                  ),
                                                  maxLines: 1,
                                                  overflow: TextOverflow.ellipsis,
                                                ),
                                                SizedBox(height: 8),
                                                Row(
                                                  children: [
                                                    Container(
                                                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                                      decoration: BoxDecoration(
                                                        color: primaryColor.withOpacity(0.2),
                                                        borderRadius: BorderRadius.circular(8),
                                                      ),
                                                      child: Text(
                                                        "${groupe["montantCotisation"] ?? '0'} FCFA",
                                                        style: GoogleFonts.poppins(
                                                          color: primaryColor,
                                                          fontSize: 12,
                                                          fontWeight: FontWeight.w600,
                                                        ),
                                                      ),
                                                    ),
                                                    SizedBox(width: 10),
                                                    Container(
                                                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                                      decoration: BoxDecoration(
                                                        color: successColor.withOpacity(0.2),
                                                        borderRadius: BorderRadius.circular(8),
                                                      ),
                                                      child: Text(
                                                        groupe["frequence"] ?? "Non défini",
                                                        style: GoogleFonts.poppins(
                                                          color: successColor,
                                                          fontSize: 12,
                                                          fontWeight: FontWeight.w600,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildQuickAction({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: darkColor,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: whiteColor.withOpacity(0.1)),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(15),
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              children: [
                Icon(
                  icon,
                  color: primaryColor,
                  size: 28,
                ),
                SizedBox(height: 8),
                Text(
                  label,
                  style: GoogleFonts.poppins(
                    color: whiteColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Color _getRoleColor() {
    String role = user["role"] ?? "membre";
    switch (role) {
      case "super_admin":
        return Color(0xFF9C27B0);
      case "admin":
        return Color(0xFF2196F3);
      default:
        return primaryColor;
    }
  }

  String _getRoleText() {
    String role = user["role"] ?? "membre";
    switch (role) {
      case "super_admin":
        return "Super Admin";
      case "admin":
        return "Administrateur";
      default:
        return "Membre";
    }
  }

  void _showPaymentDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: darkColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Row(
            children: [
              Icon(
                Icons.payment,
                color: primaryColor,
                size: 24,
              ),
              SizedBox(width: 12),
              Text(
                "Paiement de Cotisation",
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  color: whiteColor,
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Pour effectuer un paiement, contactez le super administrateur:",
                style: GoogleFonts.poppins(
                  color: whiteColor.withOpacity(0.8),
                  fontSize: 14,
                ),
              ),
              SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: primaryColor.withOpacity(0.3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.phone,
                          color: primaryColor,
                          size: 20,
                        ),
                        SizedBox(width: 8),
                        Text(
                          "775335720",
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: primaryColor,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 8),
                    Text(
                      "Numéro du Super Administrateur",
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: whiteColor.withOpacity(0.7),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 16),
              Container(
                width: double.infinity,
                child: ElevatedButton.icon(
                  icon: Icon(Icons.call, size: 20),
                  label: Text(
                    "Appeler maintenant",
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: successColor,
                    foregroundColor: whiteColor,
                    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    elevation: 5,
                  ),
                  onPressed: () {
                    // Utiliser URL tel pour appeler directement
                    _launchPhoneCall("775335720");
                  },
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                "Fermer",
                style: GoogleFonts.poppins(
                  color: primaryColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _launchPhoneCall(String phoneNumber) {
    // Pour le web, on montre juste le numéro
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Veuillez appeler le numéro: $phoneNumber"),
        backgroundColor: successColor,
        duration: Duration(seconds: 5),
      ),
    );
  }
}