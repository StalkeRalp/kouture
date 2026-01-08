import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../../models/product.dart';
import '../../models/measurements.dart';
import '../../models/order.dart';
import '../../services/appointment_service.dart';
import '../../services/auth_service.dart';
import '../../services/order_service.dart';

class BookAppointmentScreen extends StatefulWidget {
  final Product product;
  final Measurements? measurements;

  const BookAppointmentScreen({
    super.key,
    required this.product,
    this.measurements,
  });

  @override
  State<BookAppointmentScreen> createState() => _BookAppointmentScreenState();
}

class _BookAppointmentScreenState extends State<BookAppointmentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _notesController = TextEditingController();
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    try {
      final DateTime now = DateTime.now();
      final DateTime initialDate = _selectedDate ?? now.add(const Duration(days: 1));
      
      final DateTime? picked = await showDatePicker(
        context: context,
        initialDate: initialDate,
        firstDate: now,
        lastDate: now.add(const Duration(days: 365)),
        locale: const Locale('fr', 'FR'),
        builder: (context, child) {
          return Theme(
            data: Theme.of(context).copyWith(
              colorScheme: ColorScheme.light(
                primary: Theme.of(context).colorScheme.primary,
                onPrimary: Colors.white,
                surface: Colors.white,
                onSurface: Colors.black87,
              ),
            ),
            child: child!,
          );
        },
      );
      
      if (picked != null && mounted) {
        setState(() {
          _selectedDate = picked;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur lors de la sélection de la date: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _selectTime() async {
    try {
      final TimeOfDay initialTime = _selectedTime ?? TimeOfDay.now();
      
      final TimeOfDay? picked = await showTimePicker(
        context: context,
        initialTime: initialTime,
        builder: (context, child) {
          return Theme(
            data: Theme.of(context).copyWith(
              colorScheme: ColorScheme.light(
                primary: Theme.of(context).colorScheme.primary,
                onPrimary: Colors.white,
                surface: Colors.white,
                onSurface: Colors.black87,
              ),
            ),
            child: child!,
          );
        },
      );
      
      if (picked != null && mounted) {
        setState(() {
          _selectedTime = picked;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur lors de la sélection de l\'heure: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _bookAppointment() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedDate == null || _selectedTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez sélectionner une date et une heure'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final dateTime = DateTime(
      _selectedDate!.year,
      _selectedDate!.month,
      _selectedDate!.day,
      _selectedTime!.hour,
      _selectedTime!.minute,
    );

    if (dateTime.isBefore(DateTime.now())) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('La date et l\'heure doivent être dans le futur'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final authService = Provider.of<AuthService>(context, listen: false);
    final appointmentService =
        Provider.of<AppointmentService>(context, listen: false);

    // Fetch tailor info to check availability
    final tailor = await authService.fetchUserById(widget.product.tailorId);
    if (tailor != null && tailor.availability != null) {
      final dayName = DateFormat('EEEE', 'fr_FR').format(_selectedDate!);
      // Ensure dayName starts with uppercase to match our map keys
      final formattedDay = dayName[0].toUpperCase() + dayName.substring(1);
      
      if (tailor.availability![formattedDay] == false) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Désolé, ce couturier n\'est pas disponible le $formattedDay.'),
              backgroundColor: Colors.orange,
            ),
          );
        }
        return;
      }
    }

    final success = await appointmentService.bookAppointment(
      clientId: authService.currentUser!.id,
      tailorId: widget.product.tailorId,
      productId: widget.product.id,
      dateTime: dateTime,
      notes: _notesController.text.trim(),
    );

    if (!mounted) return;

    if (success) {
      // If measurements provided, create custom order
      if (widget.measurements != null) {
        final orderService = Provider.of<OrderService>(context, listen: false);
        final order = Order(
          id: const Uuid().v4(),
          clientId: authService.currentUser!.id,
          tailorId: widget.product.tailorId,
          productId: widget.product.id,
          productName: widget.product.name,
          productImageUrl: widget.product.imageUrls.isNotEmpty ? widget.product.imageUrls.first : null,
          price: widget.product.price,
          status: OrderStatus.pending,
          createdAt: DateTime.now(),
          measurements: widget.measurements!.toJson(),
        );
        
        await orderService.createOrder(order);
      }
      
      if (!mounted) return;
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.measurements != null 
              ? 'Rendez-vous et commande créés avec succès !'
              : 'Rendez-vous réservé avec succès !'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context);
      if (widget.measurements != null && mounted) {
        Navigator.pop(context); // Pop measurements screen too
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            appointmentService.error ?? 'Erreur lors de la réservation',
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Prendre rendez-vous'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Informations du produit
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.product.name,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        widget.product.description,
                        style: TextStyle(
                          color: Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${widget.product.price.toStringAsFixed(0)} FCFA',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              // Sélection de la date
              Text(
                'Date',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: _selectDate,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: _selectedDate != null
                          ? Theme.of(context).colorScheme.primary
                          : Colors.grey[300]!,
                      width: _selectedDate != null ? 2 : 1,
                    ),
                    borderRadius: BorderRadius.circular(8),
                    color: _selectedDate != null
                        ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.05)
                        : Colors.transparent,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.calendar_today,
                        color: _selectedDate != null
                            ? Theme.of(context).colorScheme.primary
                            : Colors.grey[600],
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Text(
                          _selectedDate != null
                              ? DateFormat('EEEE dd MMMM yyyy', 'fr_FR')
                                  .format(_selectedDate!)
                              : 'Sélectionner une date',
                          style: TextStyle(
                            color: _selectedDate != null
                                ? Colors.black87
                                : Colors.grey[600],
                            fontWeight: _selectedDate != null
                                ? FontWeight.w500
                                : FontWeight.normal,
                          ),
                        ),
                      ),
                      if (_selectedDate != null)
                        Icon(
                          Icons.check_circle,
                          color: Theme.of(context).colorScheme.primary,
                          size: 20,
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // Sélection de l'heure
              Text(
                'Heure',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: _selectTime,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: _selectedTime != null
                          ? Theme.of(context).colorScheme.primary
                          : Colors.grey[300]!,
                      width: _selectedTime != null ? 2 : 1,
                    ),
                    borderRadius: BorderRadius.circular(8),
                    color: _selectedTime != null
                        ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.05)
                        : Colors.transparent,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.access_time,
                        color: _selectedTime != null
                            ? Theme.of(context).colorScheme.primary
                            : Colors.grey[600],
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Text(
                          _selectedTime != null
                              ? _selectedTime!.format(context)
                              : 'Sélectionner une heure',
                          style: TextStyle(
                            color: _selectedTime != null
                                ? Colors.black87
                                : Colors.grey[600],
                            fontWeight: _selectedTime != null
                                ? FontWeight.w500
                                : FontWeight.normal,
                          ),
                        ),
                      ),
                      if (_selectedTime != null)
                        Icon(
                          Icons.check_circle,
                          color: Theme.of(context).colorScheme.primary,
                          size: 20,
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // Notes
              TextFormField(
                controller: _notesController,
                decoration: const InputDecoration(
                  labelText: 'Notes (optionnel)',
                  hintText: 'Ajoutez des informations supplémentaires...',
                  border: OutlineInputBorder(),
                ),
                maxLines: 4,
              ),
              const SizedBox(height: 24),
              // Bouton de confirmation
              ElevatedButton(
                onPressed: _bookAppointment,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text(
                  'Confirmer le rendez-vous',
                  style: TextStyle(fontSize: 16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

