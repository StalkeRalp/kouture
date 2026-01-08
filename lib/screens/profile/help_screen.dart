import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final faqs = [
      {
        'question': 'Comment passer une commande ?',
        'answer':
            'Parcourez le catalogue, sélectionnez un produit, puis cliquez sur "Réserver un rendez-vous" pour discuter avec le couturier.',
      },
      {
        'question': 'Quels sont les modes de paiement acceptés ?',
        'answer':
            'Nous acceptons Mobile Money (MTN, Orange), les cartes bancaires et le paiement à la livraison.',
      },
      {
        'question': 'Comment suivre ma commande ?',
        'answer':
            'Allez dans l\'onglet "Suivi" pour voir l\'état de toutes vos commandes en temps réel.',
      },
      {
        'question': 'Puis-je annuler une commande ?',
        'answer':
            'Oui, vous pouvez annuler une commande avant qu\'elle ne soit en cours de fabrication. Contactez le couturier via le chat.',
      },
    ];

    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A1A1A),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Aide',
          style: GoogleFonts.playfairDisplay(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: faqs.length,
        itemBuilder: (context, index) {
          final faq = faqs[index];
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: const Color(0xFF1A1A1A),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: Colors.white.withOpacity(0.05),
              ),
            ),
            child: Theme(
              data: Theme.of(context).copyWith(
                dividerColor: Colors.transparent,
              ),
              child: ExpansionTile(
                tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                title: Text(
                  faq['question'] as String,
                  style: GoogleFonts.lato(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                iconColor: const Color(0xFFD4AF37),
                collapsedIconColor: Colors.white54,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    child: Text(
                      faq['answer'] as String,
                      style: GoogleFonts.lato(
                        color: Colors.white70,
                        fontSize: 14,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
