import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/auth_service.dart';
import '../../models/user.dart';

class MeasurementBookScreen extends StatefulWidget {
  const MeasurementBookScreen({super.key});

  @override
  State<MeasurementBookScreen> createState() => _MeasurementBookScreenState();
}

class _MeasurementBookScreenState extends State<MeasurementBookScreen> {
  List<User>? _clients;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadClients();
  }

  Future<void> _loadClients() async {
    final authService = Provider.of<AuthService>(context, listen: false);
    final tailorId = authService.currentUser?.id;
    if (tailorId != null) {
      final clients = await authService.fetchTailorClients(tailorId);
      if (mounted) {
        setState(() {
          _clients = clients;
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1625),
      appBar: AppBar(
        title: Text(
          'Cahier de Mesures',
          style: GoogleFonts.playfairDisplay(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFFD4AF37)))
          : _clients == null || _clients!.isEmpty
              ? _buildEmptyState()
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _clients!.length,
                  itemBuilder: (context, index) {
                    final client = _clients![index];
                    return _buildClientCard(client);
                  },
                ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.menu_book, size: 64, color: Colors.grey[700]),
          const SizedBox(height: 16),
          Text(
            'Votre cahier est vide',
            style: GoogleFonts.lato(color: Colors.white, fontSize: 18),
          ),
          const SizedBox(height: 8),
          Text(
            'Les clients apparaîtront ici\naprès leur première commande.',
            textAlign: TextAlign.center,
            style: GoogleFonts.lato(color: Colors.grey[400]),
          ),
        ],
      ),
    );
  }

  Widget _buildClientCard(User client) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF2A2635),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: CircleAvatar(
          radius: 28,
          backgroundColor: const Color(0xFFD4AF37).withValues(alpha: 0.1),
          child: Text(
            client.name[0].toUpperCase(),
            style: const TextStyle(color: Color(0xFFD4AF37), fontWeight: FontWeight.bold),
          ),
        ),
        title: Text(
          client.name,
          style: GoogleFonts.lato(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(client.email, style: TextStyle(color: Colors.grey[400], fontSize: 12)),
            const SizedBox(height: 8),
            _buildMeasurementSummary(client.measurements),
          ],
        ),
        trailing: const Icon(Icons.chevron_right, color: Color(0xFFD4AF37)),
        onTap: () => _showMeasurementEditor(client),
      ),
    );
  }

  Widget _buildMeasurementSummary(Map<String, dynamic>? measurements) {
    if (measurements == null || measurements.isEmpty) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.orange.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(4),
        ),
        child: const Text(
          'Mesures manquantes',
          style: TextStyle(color: Colors.orange, fontSize: 10, fontWeight: FontWeight.bold),
        ),
      );
    }

    return Wrap(
      spacing: 8,
      children: [
        if (measurements['chest'] != null) _miniStat('Poitrine', measurements['chest']),
        if (measurements['waist'] != null) _miniStat('Taille', measurements['waist']),
      ],
    );
  }

  Widget _miniStat(String label, dynamic value) {
    return Text(
      '$label: $value cm',
      style: TextStyle(color: Colors.grey[500], fontSize: 11),
    );
  }

  void _showMeasurementEditor(User client) {
    final Map<String, TextEditingController> controllers = {};
    final fields = ['chest', 'waist', 'hips', 'shoulder', 'sleeve', 'length'];
    
    for (var field in fields) {
      controllers[field] = TextEditingController(
        text: client.measurements?[field]?.toString() ?? '',
      );
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF2A2635),
        title: Text('Mesures de ${client.name}', style: const TextStyle(color: Colors.white)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: fields.map((field) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: TextField(
                controller: controllers[field],
                keyboardType: TextInputType.number,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  labelText: _getFieldLabel(field),
                  labelStyle: const TextStyle(color: Colors.white70),
                  suffixText: 'cm',
                  suffixStyle: const TextStyle(color: Colors.white24),
                  enabledBorder: const UnderlineInputBorder(borderSide: BorderSide(color: Colors.white10)),
                ),
              ),
            )).toList(),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Annuler')),
          ElevatedButton(
            onPressed: () async {
              final Map<String, dynamic> newMeasurements = {};
              controllers.forEach((key, controller) {
                if (controller.text.isNotEmpty) {
                  newMeasurements[key] = double.tryParse(controller.text) ?? controller.text;
                }
              });

              if (!context.mounted) return;
              final authService = Provider.of<AuthService>(context, listen: false);
              final success = await authService.updateUserMeasurements(client.id, newMeasurements);
              
              if (context.mounted) {
                if (success) {
                  Navigator.pop(context);
                  _loadClients(); // Refresh list
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Mesures enregistrées !'), backgroundColor: Colors.green),
                  );
                }
              }
            },
            child: const Text('Enregistrer'),
          ),
        ],
      ),
    );
  }

  String _getFieldLabel(String field) {
    switch (field) {
      case 'chest': return 'Tour de poitrine';
      case 'waist': return 'Tour de taille';
      case 'hips': return 'Tour de hanches';
      case 'shoulder': return 'Épaule à épaule';
      case 'sleeve': return 'Longueur de manche';
      case 'length': return 'Longueur totale';
      default: return field;
    }
  }
}
