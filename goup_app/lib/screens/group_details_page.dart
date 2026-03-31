import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/api_service.dart';

class GroupDetailsPage extends StatefulWidget {
  final String groupeId;
  final String token;

  GroupDetailsPage({required this.groupeId, required this.token});

  @override
  _GroupDetailsPageState createState() => _GroupDetailsPageState();
}

class _GroupDetailsPageState extends State<GroupDetailsPage> {
  Map groupeDetails = {};
  List membresAvecPaiements = [];
  bool loading = true;

  // Couleurs principales
  final Color primaryColor = Color(0xFFec6816);
  final Color darkColor = Color(0xFF1e2240);
  final Color darkerColor = Color(0xFF1b1a24);
  final Color whiteColor = Colors.white;

  @override
  void initState() {
    super.initState();
    loadGroupDetails();
  }

  Future<void> loadGroupDetails() async {
    try {
      var detailsData = await ApiService.getGroupeDetails(widget.groupeId, widget.token);
      var paiementsData = await ApiService.getGroupePayments(widget.groupeId, widget.token);

      setState(() {
        groupeDetails = detailsData ?? {};
        // Gérer le cas où paiementsData est une Map ou une List
        if (paiementsData is Map) {
          membresAvecPaiements = paiementsData['paiements'] ?? paiementsData['members'] ?? [];
        } else {
          membresAvecPaiements = paiementsData ?? [];
        }
        loading = false;
      });
    } catch (e) {
      setState(() {
        loading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Erreur chargement détails du groupe")),
      );
    }
  }

  String getPaymentStatus(Map membre) {
    if (membre['paiements'] == null || membre['paiements'].isEmpty) {
      return 'non_paye';
    }
    
    // Vérifier si le dernier paiement est récent (moins de 30 jours)
    if (membre['dernierPaiement'] != null) {
      DateTime dernierPaiement = DateTime.parse(membre['dernierPaiement']);
      DateTime maintenant = DateTime.now();
      Duration enJours = maintenant.difference(dernierPaiement);
      
      if (enJours.inDays <= 30) {
        return 'a_jour';
      } else {
        return 'en_retard';
      }
    }
    
    return 'non_paye';
  }

  Color getStatusColor(String status) {
    switch (status) {
      case 'a_jour':
        return Colors.green;
      case 'en_retard':
        return Colors.orange;
      case 'non_paye':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String getStatusText(String status) {
    switch (status) {
      case 'a_jour':
        return 'À jour';
      case 'en_retard':
        return 'En retard';
      case 'non_paye':
        return 'Non payé';
      default:
        return 'Inconnu';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: darkerColor,
      appBar: AppBar(
        title: Text(
          groupeDetails['nom'] ?? 'Détails du groupe',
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
            icon: Icon(Icons.refresh, color: whiteColor),
            onPressed: loadGroupDetails,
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
                    "Chargement des détails...",
                    style: GoogleFonts.poppins(
                      color: whiteColor.withOpacity(0.7),
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            )
          : RefreshIndicator(
              onRefresh: loadGroupDetails,
              color: primaryColor,
              child: SingleChildScrollView(
                physics: AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header avec logo et informations du groupe
                    _buildGroupHeader(),
                    
                    SizedBox(height: 24),
                    
                    // Statistiques des paiements
                    _buildPaymentStats(),
                    
                    SizedBox(height: 24),
                    
                    // Liste des membres
                    _buildMembersList(),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildGroupHeader() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [primaryColor, primaryColor.withOpacity(0.8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: primaryColor.withOpacity(0.3),
            blurRadius: 15,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: whiteColor.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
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
                      groupeDetails['nom'] ?? 'Nom du groupe',
                      style: GoogleFonts.poppins(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: whiteColor,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 4),
                    Text(
                      "ID: ${groupeDetails['id']?.toString().substring(0, groupeDetails['id'].toString().length > 8 ? 8 : groupeDetails['id'].toString().length) ?? 'N/A'}...",
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: whiteColor.withOpacity(0.8),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          
          SizedBox(height: 20),
          
          // Informations détaillées
          Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: whiteColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                _buildHeaderInfoRow(
                  Icons.attach_money,
                  "Montant cotisation",
                  "${groupeDetails['montantCotisation'] ?? 0} FCFA",
                  Colors.green,
                ),
                SizedBox(height: 12),
                _buildHeaderInfoRow(
                  Icons.schedule,
                  "Fréquence",
                  groupeDetails['frequence'] ?? 'Non spécifiée',
                  Colors.blue,
                ),
                SizedBox(height: 12),
                _buildHeaderInfoRow(
                  Icons.people,
                  "Nombre de membres",
                  "${membresAvecPaiements.length} membres",
                  Colors.orange,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderInfoRow(IconData icon, String label, String value, Color color) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: color.withOpacity(0.2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            icon,
            color: color,
            size: 20,
          ),
        ),
        SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: whiteColor.withOpacity(0.8),
                ),
              ),
              Text(
                value,
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: whiteColor,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPaymentStats() {
    int aJour = membresAvecPaiements.where((m) => getPaymentStatus(m) == 'a_jour').length;
    int enRetard = membresAvecPaiements.where((m) => getPaymentStatus(m) == 'en_retard').length;
    int nonPaye = membresAvecPaiements.where((m) => getPaymentStatus(m) == 'non_paye').length;
    
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: darkColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: whiteColor.withOpacity(0.1),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.analytics,
                color: primaryColor,
                size: 24,
              ),
              SizedBox(width: 12),
              Text(
                "Statistiques des paiements",
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: whiteColor,
                ),
              ),
            ],
          ),
          
          SizedBox(height: 20),
          
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatCard("À jour", aJour, Colors.green),
              _buildStatCard("En retard", enRetard, Colors.orange),
              _buildStatCard("Non payé", nonPaye, Colors.red),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String label, int count, Color color) {
    return Expanded(
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 8),
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: color.withOpacity(0.3),
            width: 1,
          ),
        ),
        child: Column(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                borderRadius: BorderRadius.circular(25),
              ),
              child: Center(
                child: Text(
                  count.toString(),
                  style: GoogleFonts.poppins(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
              ),
            ),
            SizedBox(height: 8),
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: color,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMembersList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.people,
              color: primaryColor,
              size: 24,
            ),
            SizedBox(width: 12),
            Text(
              "Membres du groupe",
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: whiteColor,
              ),
            ),
            Spacer(),
            Text(
              "${membresAvecPaiements.length} membres",
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: whiteColor.withOpacity(0.7),
              ),
            ),
          ],
        ),
        
        SizedBox(height: 16),
        
        ListView.builder(
          shrinkWrap: true,
          physics: NeverScrollableScrollPhysics(),
          itemCount: membresAvecPaiements.length,
          itemBuilder: (context, index) {
            var membre = membresAvecPaiements[index];
            // Extraire les infos utilisateur directement du membre
            String nom = membre['nom'] ?? '';
            String prenom = membre['prenom'] ?? '';
            String telephone = membre['telephone'] ?? '';
            String status = getPaymentStatus(membre);
            
            return Container(
              margin: EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: darkColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: whiteColor.withOpacity(0.1),
                  width: 1,
                ),
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () {
                    _showMemberDetails(membre, {
                      'nom': nom,
                      'prenom': prenom,
                      'telephone': telephone
                    }, status);
                  },
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Row(
                      children: [
                        // Avatar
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
                            Icons.person,
                            color: whiteColor,
                            size: 24,
                          ),
                        ),
                        
                        SizedBox(width: 16),
                        
                        // Informations du membre
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "$prenom $nom".trim(),
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 16,
                                  color: whiteColor,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              SizedBox(height: 4),
                              Text(
                                telephone,
                                style: GoogleFonts.poppins(
                                  color: whiteColor.withOpacity(0.7),
                                  fontSize: 14,
                                ),
                              ),
                              SizedBox(height: 8),
                              Row(
                                children: [
                                  Container(
                                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: getStatusColor(status).withOpacity(0.2),
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: getStatusColor(status).withOpacity(0.5),
                                        width: 1,
                                      ),
                                    ),
                                    child: Text(
                                      getStatusText(status),
                                      style: GoogleFonts.poppins(
                                        color: getStatusColor(status),
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: 8),
                                  if (membre['totalPaye'] != null && membre['totalPaye'] > 0) ...[
                                    Icon(
                                      Icons.attach_money,
                                      color: Colors.green,
                                      size: 16,
                                    ),
                                    SizedBox(width: 4),
                                    Text(
                                      "${membre['totalPaye']} FCFA",
                                      style: GoogleFonts.poppins(
                                        color: Colors.green,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                  if (membre['nombrePaiements'] != null && membre['nombrePaiements'] > 0) ...[
                                    SizedBox(width: 8),
                                    Container(
                                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: primaryColor.withOpacity(0.2),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        "${membre['nombrePaiements']} paiement${membre['nombrePaiements'] > 1 ? 's' : ''}",
                                        style: GoogleFonts.poppins(
                                          color: primaryColor,
                                          fontSize: 10,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ],
                          ),
                        ),
                        
                        // Icône de navigation
                        Icon(
                          Icons.chevron_right,
                          color: whiteColor.withOpacity(0.5),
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
    );
  }

  void _showMemberDetails(Map membre, Map user, String status) {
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
                Icons.person,
                color: primaryColor,
                size: 24,
              ),
              SizedBox(width: 12),
              Text(
                "Détails du membre",
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  color: whiteColor,
                ),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildDetailRow("Nom", "${user['prenom'] ?? ''} ${user['nom'] ?? ''}"),
                _buildDetailRow("Téléphone", user['telephone'] ?? ''),
                _buildDetailRow("Statut", getStatusText(status)),
                if (membre['totalPaye'] != null)
                  _buildDetailRow("Total payé", "${membre['totalPaye']} FCFA"),
                if (membre['nombrePaiements'] != null)
                  _buildDetailRow("Nbre paiements", "${membre['nombrePaiements']}"),
                if (membre['dernierPaiement'] != null)
                  _buildDetailRow("Dernier paiement", _formatDate(membre['dernierPaiement'])),
              ],
            ),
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

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: GoogleFonts.poppins(
                color: whiteColor.withOpacity(0.7),
                fontSize: 12,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: GoogleFonts.poppins(
                color: whiteColor,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(String dateString) {
    try {
      DateTime date = DateTime.parse(dateString);
      return "${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}";
    } catch (e) {
      return dateString;
    }
  }
}
