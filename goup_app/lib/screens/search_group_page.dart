import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/api_service.dart';
import 'join_group_page.dart';

class SearchGroupPage extends StatefulWidget {
  final String? token; // Token optionnel pour utilisateurs déjà connectés

  SearchGroupPage({Key? key, this.token});

  @override
  _SearchGroupPageState createState() => _SearchGroupPageState();
}

class _SearchGroupPageState extends State<SearchGroupPage> {
  List groupes = [];
  List filteredGroupes = [];
  bool loading = true;
  TextEditingController searchController = TextEditingController();
  bool searching = false;

  // Couleurs principales
  final Color primaryColor = Color(0xFFec6816);
  final Color darkColor = Color(0xFF1e2240);
  final Color darkerColor = Color(0xFF1b1a24);
  final Color whiteColor = Colors.white;

  @override
  void initState() {
    super.initState();
    loadGroupes();
  }

  // Charger tous les groupes depuis l'API publique
  loadGroupes() async {
    try {
      var data = await ApiService.getAllPublicGroupes();

      setState(() {
        groupes = data ?? [];
        filteredGroupes = data ?? [];
        loading = false;
      });
    } catch (e) {
      setState(() {
        loading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Erreur chargement groupes"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // Recherche avec API backend publique
  Future<void> searchGroupes(String query) async {
    if (query.isEmpty) {
      setState(() {
        filteredGroupes = List.from(groupes);
        searching = false;
      });
      return;
    }

    setState(() {
      searching = true;
    });

    try {
      var data = await ApiService.searchPublicGroup(query);
      
      setState(() {
        filteredGroupes = data ?? [];
        searching = false;
      });
    } catch (e) {
      setState(() {
        searching = false;
      });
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
                "Rechercher un groupe",
                style: GoogleFonts.poppins(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: whiteColor,
                ),
              ),

              SizedBox(height: 8),

              Text(
                "Trouvez votre tontine",
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  color: whiteColor.withOpacity(0.7),
                ),
              ),

              SizedBox(height: 40),

              // Barre de recherche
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
                    TextField(
                      controller: searchController,
                      style: GoogleFonts.poppins(
                        color: whiteColor,
                        fontSize: 16,
                      ),
                      onChanged: (value) {
                        if (value.isEmpty) {
                          setState(() {
                            filteredGroupes = List.from(groupes);
                          });
                        }
                      },
                      onSubmitted: (value) {
                        searchGroupes(value);
                      },
                      decoration: InputDecoration(
                        labelText: "Nom du groupe",
                        labelStyle: GoogleFonts.poppins(
                          color: whiteColor.withOpacity(0.7),
                        ),
                        prefixIcon: Icon(
                          Icons.search,
                          color: primaryColor,
                        ),
                        suffixIcon: searching
                            ? Padding(
                                padding: EdgeInsets.all(12),
                                child: SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
                                  ),
                                ),
                              )
                            : IconButton(
                                icon: Icon(
                                  Icons.clear,
                                  color: whiteColor.withOpacity(0.7),
                                ),
                                onPressed: () {
                                  searchController.clear();
                                  setState(() {
                                    filteredGroupes = List.from(groupes);
                                  });
                                },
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

                    // Boutons de recherche rapide
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            height: 40,
                            decoration: BoxDecoration(
                              color: primaryColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: primaryColor.withOpacity(0.3),
                              ),
                            ),
                            child: TextButton(
                              onPressed: () {
                                searchGroupes("tontine");
                                searchController.text = "tontine";
                              },
                              child: Text(
                                "Tontine",
                                style: GoogleFonts.poppins(
                                  color: primaryColor,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: Container(
                            height: 40,
                            decoration: BoxDecoration(
                              color: primaryColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: primaryColor.withOpacity(0.3),
                              ),
                            ),
                            child: TextButton(
                              onPressed: () {
                                searchGroupes("épargne");
                                searchController.text = "épargne";
                              },
                              child: Text(
                                "Épargne",
                                style: GoogleFonts.poppins(
                                  color: primaryColor,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: Container(
                            height: 40,
                            decoration: BoxDecoration(
                              color: primaryColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: primaryColor.withOpacity(0.3),
                              ),
                            ),
                            child: TextButton(
                              onPressed: () {
                                searchGroupes("caisse");
                                searchController.text = "caisse";
                              },
                              child: Text(
                                "Caisse",
                                style: GoogleFonts.poppins(
                                  color: primaryColor,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              SizedBox(height: 30),

              // Résultats
              loading
                  ? Center(
                      child: CircularProgressIndicator(
                        color: primaryColor,
                      ),
                    )
                  : filteredGroupes.isEmpty
                      ? Container(
                          padding: EdgeInsets.all(40),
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
                              Icon(
                                Icons.search_off,
                                size: 64,
                                color: whiteColor.withOpacity(0.5),
                              ),
                              SizedBox(height: 16),
                              Text(
                                "Aucun groupe trouvé",
                                style: GoogleFonts.poppins(
                                  color: whiteColor.withOpacity(0.7),
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              SizedBox(height: 8),
                              Text(
                                "Essayez avec d'autres mots-clés",
                                style: GoogleFonts.poppins(
                                  color: whiteColor.withOpacity(0.5),
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          shrinkWrap: true,
                          physics: NeverScrollableScrollPhysics(),
                          itemCount: filteredGroupes.length,
                          itemBuilder: (context, index) {
                            var groupe = filteredGroupes[index];
                            
                            return Container(
                              margin: EdgeInsets.only(bottom: 16),
                              decoration: BoxDecoration(
                                color: darkColor,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: whiteColor.withOpacity(0.1),
                                  width: 1,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.2),
                                    blurRadius: 10,
                                    offset: Offset(0, 5),
                                  ),
                                ],
                              ),
                              child: InkWell(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => JoinGroupPage(
                                        groupe: {}, // Groupe vide, l'utilisateur entrera le code
                                        token: widget.token,
                                      ),
                                    ),
                                  );
                                },
                                borderRadius: BorderRadius.circular(20),
                                child: Padding(
                                  padding: EdgeInsets.all(20),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 60,
                                        height: 60,
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            colors: [primaryColor, primaryColor.withOpacity(0.8)],
                                            begin: Alignment.topLeft,
                                            end: Alignment.bottomRight,
                                          ),
                                          borderRadius: BorderRadius.circular(16),
                                        ),
                                        child: Icon(
                                          Icons.groups,
                                          color: whiteColor,
                                          size: 30,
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
                                                color: whiteColor,
                                                fontSize: 18,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                            SizedBox(height: 4),
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: Container(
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
                                                      overflow: TextOverflow.ellipsis,
                                                    ),
                                                  ),
                                                ),
                                                SizedBox(width: 8),
                                                Expanded(
                                                  child: Container(
                                                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                                    decoration: BoxDecoration(
                                                      color: whiteColor.withOpacity(0.2),
                                                      borderRadius: BorderRadius.circular(8),
                                                    ),
                                                    child: Text(
                                                      groupe["frequence"] ?? "Non spécifié",
                                                      style: GoogleFonts.poppins(
                                                        color: whiteColor,
                                                        fontSize: 12,
                                                        fontWeight: FontWeight.w500,
                                                      ),
                                                      overflow: TextOverflow.ellipsis,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                      Icon(
                                        Icons.arrow_forward_ios,
                                        color: whiteColor.withOpacity(0.5),
                                        size: 20,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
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
      ),
    );
  }
}