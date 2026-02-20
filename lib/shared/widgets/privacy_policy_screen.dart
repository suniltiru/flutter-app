import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/providers/theme_provider.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode(context);

    return Scaffold(
      backgroundColor:
          isDark ? const Color(0xFF121212) : const Color(0xFFFFF5F5),
      appBar: AppBar(
        backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        foregroundColor: isDark ? Colors.white : Colors.black87,
        elevation: 0,
        title: const Text(
          'Privacy Policy',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios,
            color: isDark ? Colors.white : Colors.black87,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Container(
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Center(
                child: Column(
                  children: [
                    Text(
                      'PRIVACY POLICY MUA MATCH',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Versie 1 - Laatst bijgewerkt: 01-06-2024',
                      style: TextStyle(
                        fontSize: 14,
                        color: isDark ? Colors.grey[400] : Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // Inleiding
              _buildSection(
                title: 'Inleiding',
                content:
                    'Welkom bij MUA Match BV, ingeschreven in het Handelsregister onder KvK-nummer 91422876. Wij hechten veel waarde aan uw privacy en zorgen ervoor dat alle persoonlijke gegevens die u aan ons verstrekt, met de grootst mogelijke zorg en vertrouwelijkheid worden behandeld. Deze privacy policy beschrijft hoe wij omgaan met uw persoonlijke gegevens wanneer u gebruik maakt van onze applicatie.',
                isDark: isDark,
              ),

              // 1. Verzameling en Gebruik van Gegevens
              _buildSection(
                title: '1. Verzameling en Gebruik van Gegevens',
                content:
                    'MUA Match BV verzamelt en gebruikt persoonlijke gegevens voor de volgende doeleinden:\n\n'
                    '• Registratie en Profielinformatie: Wanneer u zich registreert als make-up-artist of klant, verzamelen wij gegevens zoals uw naam, e-mailadres, telefoonnummer, en eventuele andere contactinformatie die nodig is voor het aanmaken van een profiel.\n\n'
                    '• Betalingsinformatie: Voor het verwerken van maandelijkse abonnementskosten verzamelen wij betalingsinformatie zoals bankrekeningnummers of andere betaalmethoden.\n\n'
                    '• Communicatie: Wij gebruiken uw contactgegevens om u te informeren over updates, wijzigingen en andere relevante informatie met betrekking tot onze diensten.\n\n'
                    '• Dienstenlevering: Om make-up-artists en klanten met elkaar te verbinden en onze diensten efficiënt te leveren.\n\n'
                    '• Technische gegevens: IP-adres, browsertype, apparaat informatie.\n\n'
                    '• Gebruik van de applicatie: Zoekgeschiedenis, klikgedrag, en voorkeuren.',
                isDark: isDark,
              ),

              // 2. Delen van Gegevens
              _buildSection(
                title: '2. Delen van Gegevens',
                content:
                    'Wij delen uw gegevens niet met derden, tenzij dit noodzakelijk is voor de uitvoering van onze diensten of indien wij wettelijk verplicht zijn dit te doen. In gevallen waarin gegevens worden gedeeld, zorgen wij ervoor dat uw privacy rechten worden gewaarborgd.\n\n'
                    'Uw gegevens worden alleen gedeeld met derden in de volgende gevallen:\n\n'
                    '• Dienstverleners: Met derden die diensten voor ons uitvoeren, zoals betalingsverwerkers en IT-dienstverleners.\n\n'
                    '• Wettelijke verplichtingen: Wanneer wij wettelijk verplicht zijn om gegevens te delen.\n\n'
                    '• Bedrijfsoverdrachten: In geval van een fusie, overname of verkoop van (een deel van) ons bedrijf.',
                isDark: isDark,
              ),

              // 3. Gebruik van Gegevens
              _buildSection(
                title: '3. Gebruik van Gegevens',
                content:
                    'Wij gebruiken uw gegevens voor de volgende doeleinden:\n\n'
                    '• Registratie en authenticatie: Om u als gebruiker te registreren en te verifiëren.\n\n'
                    '• Dienstverlening: Om make-up-artists en klanten met elkaar te verbinden en onze diensten efficiënt te leveren.\n\n'
                    '• Betalingen verwerken: Voor het innen van maandelijkse abonnementskosten.\n\n'
                    '• Communicatie: Om u te informeren over updates, wijzigingen en andere relevante informatie.\n\n'
                    '• Analyse en verbetering: Om onze diensten te analyseren en te verbeteren.',
                isDark: isDark,
              ),

              // 4. Rechtsgrond voor Gegevensverwerking
              _buildSection(
                title: '4. Rechtsgrond voor Gegevensverwerking',
                content:
                    'Wij verwerken uw gegevens op basis van de volgende rechtsgronden:\n\n'
                    '• Toestemming: Voor zover u expliciete toestemming hebt gegeven voor de verwerking van uw gegevens.\n\n'
                    '• Uitvoering van een overeenkomst: Voor de noodzakelijke verwerking om onze diensten te leveren.\n\n'
                    '• Wettelijke verplichtingen: Voor zover wij wettelijk verplicht zijn om uw gegevens te verwerken.\n\n'
                    '• Gerechtvaardigd belang: Voor zover noodzakelijk voor de behartiging van onze gerechtvaardigde belangen, zoals beveiliging, analyse en verbetering van onze diensten.',
                isDark: isDark,
              ),

              // 5. Bewaring van Gegevens
              _buildSection(
                title: '5. Bewaring van Gegevens',
                content:
                    'Wij bewaren uw persoonlijke gegevens zolang als nodig is voor de doeleinden zoals beschreven in deze privacy policy, tenzij een langere bewaartermijn vereist of toegestaan is door de wet. Zodra u uw abonnement opzegt, worden uw gegevens verwijderd uit onze systemen, met uitzondering van gegevens die nodig zijn voor administratieve of wettelijke verplichtingen. Om een verzoek in te dienen voor inzage, rectificatie of verwijdering van uw gegevens, kunt u een e-mail sturen naar info@muamatch.com met een kopie van uw identiteitsbewijs om uw identiteit te verifiëren. Wij zullen binnen twee maanden op uw verzoek reageren.',
                isDark: isDark,
              ),

              // 6. Beveiliging van Gegevens
              _buildSection(
                title: '6. Beveiliging van Gegevens',
                content:
                    'Wij nemen passende technische en organisatorische maatregelen om uw persoonlijke gegevens te beschermen tegen verlies, misbruik, onbevoegde toegang, openbaarmaking, wijziging of vernietiging. Dit omvat beveiligingsmaatregelen zoals encryptie, firewalls en beveiligde servers.',
                isDark: isDark,
              ),

              // 7. Uw Rechten
              _buildSection(
                title: '7. Uw Rechten',
                content:
                    'U heeft de volgende rechten met betrekking tot uw persoonlijke gegevens:\n\n'
                    '• Recht op inzage: U heeft het recht om uw gegevens in te zien.\n\n'
                    '• Recht op rectificatie: U heeft het recht om onjuiste gegevens te corrigeren.\n\n'
                    '• Recht op verwijdering: U heeft het recht om uw gegevens te laten verwijderen.\n\n'
                    '• Recht op beperking van de verwerking: U heeft het recht om de verwerking van uw gegevens te beperken.\n\n'
                    '• Recht op overdraagbaarheid: U heeft het recht om uw gegevens in een gestructureerd, gangbaar en machine leesbaar formaat te ontvangen.\n\n'
                    '• Recht van bezwaar: U heeft het recht om bezwaar te maken tegen de verwerking van uw gegevens.\n\n'
                    '• Recht om toestemming in te trekken: U heeft het recht om uw toestemming voor de verwerking van uw gegevens in te trekken.\n\n'
                    'Voor het uitoefenen van uw rechten kunt u contact met ons opnemen via onderstaande contactinformatie.',
                isDark: isDark,
              ),

              // 8. Wijzigingen in deze Privacy Policy
              _buildSection(
                title: '8. Wijzigingen in deze Privacy Policy',
                content:
                    'Wij kunnen deze privacy policy van tijd tot tijd wijzigen. Eventuele wijzigingen zullen op onze website en via onze applicatie bekend worden gemaakt. Wij raden u aan om regelmatig onze privacy policy te raadplegen om op de hoogte te blijven van eventuele aanpassingen.',
                isDark: isDark,
              ),

              // 9. Contactinformatie
              _buildSection(
                title: '9. Contactinformatie',
                content:
                    'Voor vragen of opmerkingen over deze privacy policy kunt u contact met ons opnemen via:\n\n'
                    'MUA Match BV\n'
                    'info@muamatch.com\n'
                    'Telefoonnummer: +31641881564\n\n'
                    'Eerdere versies van deze privacy policy zijn op verzoek beschikbaar.',
                isDark: isDark,
              ),

              // Slotverklaring
              _buildSection(
                title: 'Slotverklaring',
                content:
                    'Door gebruik te maken van de MUA Match-applicatie stemt u in met de voorwaarden van deze privacy policy. Wij danken u voor uw vertrouwen in MUA Match BV.',
                isDark: isDark,
              ),

              const SizedBox(height: 32),

              // Footer
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isDark ? Colors.grey[800] : Colors.grey[100],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: const Color(0xFFF15E66),
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Deze privacy policy is van toepassing op alle gebruikers van de MUA Match applicatie.',
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark ? Colors.grey[300] : Colors.grey[600],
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

  Widget _buildSection({
    required String title,
    required String content,
    required bool isDark,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          content,
          style: TextStyle(
            fontSize: 14,
            height: 1.6,
            color: isDark ? Colors.grey[300] : Colors.grey[700],
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}


