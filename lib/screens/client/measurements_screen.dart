// lib/screens/products/measurements_screen.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/product.dart';
import '../../models/measurements.dart';
import '../appointment/book_appointment_screen.dart';

class MeasurementsScreen extends StatefulWidget {
  final Product product;

  const MeasurementsScreen({super.key, required this.product});

  @override
  State<MeasurementsScreen> createState() => _MeasurementsScreenState();
}

class _MeasurementsScreenState extends State<MeasurementsScreen> with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  late TabController _tabController;
  
  // Controllers pour les mesures
  final _tourPoitrineController = TextEditingController();
  final _tourTailleController = TextEditingController();
  final _tourHanchesController = TextEditingController();
  final _longueurBrasController = TextEditingController();
  final _largeurEpaulesController = TextEditingController();
  final _longueurJambeController = TextEditingController();
  final _tourCouController = TextEditingController();
  final _hauteurController = TextEditingController();
  final _notesController = TextEditingController();

  int _currentStep = 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _tourPoitrineController.dispose();
    _tourTailleController.dispose();
    _tourHanchesController.dispose();
    _longueurBrasController.dispose();
    _largeurEpaulesController.dispose();
    _longueurJambeController.dispose();
    _tourCouController.dispose();
    _hauteurController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A1A1A),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'VOS MESURES',
              style: GoogleFonts.lato(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            Text(
              'Étape ${_currentStep + 1}/2',
              style: GoogleFonts.lato(
                color: Colors.white60,
                fontSize: 12,
              ),
            ),
          ],
        ),
        actions: [
          TextButton.icon(
            onPressed: _showMeasurementGuide,
            icon: const Icon(Icons.help_outline, color: Color(0xFFD4AF37), size: 20),
            label: Text(
              'Guide',
              style: GoogleFonts.lato(
                color: const Color(0xFFD4AF37),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: Column(
          children: [
            // Progress Indicator
            _buildProgressIndicator(),
            
            // Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Product Info Card
                    _buildProductCard(),
                    
                    const SizedBox(height: 24),
                    
                    // Tabs for measurement types
                    Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFF1A1A1A),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: TabBar(
                        controller: _tabController,
                        indicator: BoxDecoration(
                          color: const Color(0xFFD4AF37),
                          borderRadius: BorderRadius.circular(15),
                        ),
                        labelColor: Colors.black,
                        unselectedLabelColor: Colors.white60,
                        labelStyle: GoogleFonts.lato(fontWeight: FontWeight.bold),
                        tabs: const [
                          Tab(text: 'Haut du corps'),
                          Tab(text: 'Bas du corps'),
                        ],
                      ),
                    ),
                    
                    const SizedBox(height: 24),
                    
                    // Tab Content
                    SizedBox(
                      height: 500,
                      child: TabBarView(
                        controller: _tabController,
                        children: [
                          _buildUpperBodyMeasurements(),
                          _buildLowerBodyMeasurements(),
                        ],
                      ),
                    ),
                    
                    const SizedBox(height: 24),
                    
                    // Notes section
                    _buildNotesSection(),
                    
                    const SizedBox(height: 100),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomBar(),
    );
  }

  Widget _buildProgressIndicator() {
    return Container(
      padding: const EdgeInsets.all(20),
      color: const Color(0xFF1A1A1A),
      child: Row(
        children: [
          _buildProgressStep(0, 'Mesures', true),
          Expanded(
            child: Container(
              height: 2,
              margin: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    const Color(0xFFD4AF37),
                    _currentStep >= 1 ? const Color(0xFFD4AF37) : Colors.white24,
                  ],
                ),
              ),
            ),
          ),
          _buildProgressStep(1, 'Rendez-vous', _currentStep >= 1),
        ],
      ),
    );
  }

  Widget _buildProgressStep(int step, String label, bool isActive) {
    return Column(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: isActive
                ? const LinearGradient(
                    colors: [Color(0xFFD4AF37), Color(0xFFFFD700)],
                  )
                : null,
            color: isActive ? null : Colors.white24,
            border: Border.all(
              color: isActive ? const Color(0xFFD4AF37) : Colors.white24,
              width: 2,
            ),
          ),
          child: Center(
            child: isActive
                ? const Icon(Icons.check, color: Colors.black, size: 20)
                : Text(
                    '${step + 1}',
                    style: GoogleFonts.lato(
                      color: Colors.white60,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: GoogleFonts.lato(
            color: isActive ? const Color(0xFFD4AF37) : Colors.white60,
            fontSize: 12,
            fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ],
    );
  }

  Widget _buildProductCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFD4AF37).withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: const Color(0xFF2A2A2A),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.checkroom, color: Color(0xFFD4AF37), size: 40),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.product.name,
                  style: GoogleFonts.lato(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFE91E63), Color(0xFFF06292)],
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'SUR MESURE',
                    style: GoogleFonts.lato(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUpperBodyMeasurements() {
    return ListView(
      children: [
        Text(
          'Mesures du haut',
          style: GoogleFonts.playfairDisplay(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Toutes les mesures sont en centimètres (cm)',
          style: GoogleFonts.lato(color: Colors.white60, fontSize: 13),
        ),
        const SizedBox(height: 24),
        _buildMeasurementField(
          'Tour de poitrine',
          _tourPoitrineController,
          Icons.straighten,
          'Mesurez autour de la partie la plus large',
        ),
        _buildMeasurementField(
          'Tour de taille',
          _tourTailleController,
          Icons.straighten,
          'Mesurez à la hauteur du nombril',
        ),
        _buildMeasurementField(
          'Longueur des bras',
          _longueurBrasController,
          Icons.straighten,
          'De l\'épaule au poignet',
        ),
        _buildMeasurementField(
          'Largeur des épaules',
          _largeurEpaulesController,
          Icons.straighten,
          'D\'une épaule à l\'autre',
        ),
        _buildMeasurementField(
          'Tour de cou',
          _tourCouController,
          Icons.straighten,
          'À la base du cou',
        ),
      ],
    );
  }

  Widget _buildLowerBodyMeasurements() {
    return ListView(
      children: [
        Text(
          'Mesures du bas',
          style: GoogleFonts.playfairDisplay(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Toutes les mesures sont en centimètres (cm)',
          style: GoogleFonts.lato(color: Colors.white60, fontSize: 13),
        ),
        const SizedBox(height: 24),
        _buildMeasurementField(
          'Tour de hanches',
          _tourHanchesController,
          Icons.straighten,
          'Mesurez autour de la partie la plus large',
        ),
        _buildMeasurementField(
          'Longueur des jambes',
          _longueurJambeController,
          Icons.straighten,
          'De la taille à la cheville',
        ),
        _buildMeasurementField(
          'Hauteur totale',
          _hauteurController,
          Icons.height,
          'Votre taille en centimètres',
        ),
      ],
    );
  }

  Widget _buildMeasurementField(
    String label,
    TextEditingController controller,
    IconData icon,
    String hint,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: const Color(0xFFD4AF37), size: 20),
              const SizedBox(width: 8),
              Text(
                label,
                style: GoogleFonts.lato(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFF1A1A1A),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white.withOpacity(0.1)),
            ),
            child: TextFormField(
              controller: controller,
              keyboardType: TextInputType.number,
              style: GoogleFonts.lato(color: Colors.white, fontSize: 16),
              decoration: InputDecoration(
                suffixText: 'cm',
                suffixStyle: GoogleFonts.lato(
                  color: const Color(0xFFD4AF37),
                  fontWeight: FontWeight.bold,
                ),
                hintText: hint,
                hintStyle: GoogleFonts.lato(color: Colors.white30, fontSize: 13),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.all(16),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.note_alt_outlined, color: Color(0xFFD4AF37), size: 20),
            const SizedBox(width: 8),
            Text(
              'Notes supplémentaires',
              style: GoogleFonts.lato(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'Ajoutez des précisions sur vos préférences',
          style: GoogleFonts.lato(color: Colors.white60, fontSize: 13),
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFF1A1A1A),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withOpacity(0.1)),
          ),
          child: TextField(
            controller: _notesController,
            maxLines: 4,
            style: GoogleFonts.lato(color: Colors.white),
            decoration: InputDecoration(
              hintText: 'Ex: Préfère les vêtements amples, longueur spécifique...',
              hintStyle: GoogleFonts.lato(color: Colors.white30, fontSize: 13),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.all(16),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => Navigator.pop(context),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Colors.white24, width: 2),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  'Retour',
                  style: GoogleFonts.lato(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              flex: 2,
              child: ElevatedButton(
                onPressed: _submitMeasurements,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFE91E63),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 8,
                ),
                child: Text(
                  'CONTINUER VERS LE RDV',
                  style: GoogleFonts.lato(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showMeasurementGuide() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1A1A1A),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.help_outline, color: Color(0xFFD4AF37), size: 28),
                const SizedBox(width: 12),
                Text(
                  'Guide de mesure',
                  style: GoogleFonts.playfairDisplay(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _buildGuideItem(
              'Tour de poitrine',
              'Mesurez horizontalement autour de la partie la plus large de votre poitrine.',
            ),
            _buildGuideItem(
              'Tour de taille',
              'Mesurez autour de votre taille naturelle, généralement au niveau du nombril.',
            ),
            _buildGuideItem(
              'Tour de hanches',
              'Mesurez autour de la partie la plus large de vos hanches.',
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFE91E63).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE91E63).withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.tips_and_updates, color: Color(0xFFE91E63), size: 24),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Conseil : Portez des vêtements ajustés pour des mesures précises',
                      style: GoogleFonts.lato(
                        color: Colors.white,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFD4AF37),
                minimumSize: const Size(double.infinity, 50),
              ),
              child: const Text('Compris', style: TextStyle(color: Colors.black)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGuideItem(String title, String description) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 6,
            height: 6,
            margin: const EdgeInsets.only(top: 8),
            decoration: const BoxDecoration(
              color: Color(0xFFD4AF37),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.lato(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: GoogleFonts.lato(
                    color: Colors.white70,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _submitMeasurements() {
    final measurements = Measurements(
      tourPoitrine: double.tryParse(_tourPoitrineController.text),
      tourTaille: double.tryParse(_tourTailleController.text),
      tourHanches: double.tryParse(_tourHanchesController.text),
      longueurBras: double.tryParse(_longueurBrasController.text),
      largeurEpaules: double.tryParse(_largeurEpaulesController.text),
      longueurJambe: double.tryParse(_longueurJambeController.text),
      tourCou: double.tryParse(_tourCouController.text),
      hauteur: double.tryParse(_hauteurController.text),
      notes: _notesController.text.isNotEmpty ? _notesController.text : null,
    );

    if (measurements.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Veuillez entrer au moins une mesure',
            style: GoogleFonts.lato(),
          ),
          backgroundColor: Colors.orange,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() => _currentStep = 1);

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => BookAppointmentScreen(
          product: widget.product,
          measurements: measurements,
        ),
      ),
    );
  }
}