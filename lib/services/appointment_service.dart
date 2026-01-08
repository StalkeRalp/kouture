import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import '../models/appointment.dart';

class AppointmentService with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  List<Appointment> _appointments = [];
  bool _isLoading = false;
  String? _error;

  // Getters
  List<Appointment> get appointments => List.unmodifiable(_appointments);
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Fetch appointments for a user (client or tailor)
  Future<void> fetchAppointments(String userId, {bool isTailor = false}) async {
    _isLoading = true;
    notifyListeners();
    try {
      final field = isTailor ? 'tailorId' : 'clientId';
      final snapshot = await _firestore
          .collection('appointments')
          .where(field, isEqualTo: userId)
          .get();
      
      _appointments = snapshot.docs
          .map((doc) => Appointment.fromJson(doc.data()))
          .toList();
          
      // Sort by date descending (newest first) by default
      _appointments.sort((a, b) => b.dateTime.compareTo(a.dateTime));
      
    } catch (e) {
      _error = 'Failed to fetch appointments';
      debugPrint('Fetch appointments error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Get appointments by client ID
  List<Appointment> getClientAppointments(String clientId) {
    return _appointments
        .where((appointment) => appointment.clientId == clientId)
        .toList();
  }

  // Get appointments by tailor ID
  List<Appointment> getTailorAppointments(String tailorId) {
    return _appointments
        .where((appointment) => appointment.tailorId == tailorId)
        .toList();
  }

  // Get appointment by ID
  Appointment? getAppointmentById(String id) {
    try {
      return _appointments.firstWhere((appointment) => appointment.id == id);
    } catch (e) {
      return null;
    }
  }

  // Book a new appointment
  Future<bool> bookAppointment({
    required String clientId,
    required String tailorId,
    required String productId,
    required DateTime dateTime,
    String notes = '',
    Map<String, dynamic>? measurements,
    List<String>? referenceImages,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Check for scheduling conflicts (same tailor at the same time)
      // Note: In a real backend, this check should be done on the server (Cloud Functions)
      // or using a transaction to avoid race conditions.
      // For now, we check against our local list OR fetch specifically for validation.
      // Let's do a quick Firestore query to be safer than local list.
      final conflictQuery = await _firestore
          .collection('appointments')
          .where('tailorId', isEqualTo: tailorId)
          .get();

      final hasConflict = conflictQuery.docs.any((doc) {
        if (doc.data()['status'] == AppointmentStatus.cancelled.toString()) return false;
        final existingDate = DateTime.parse(doc.data()['dateTime']);
        return existingDate.difference(dateTime).abs() < const Duration(hours: 1);
      });

      if (hasConflict) {
        _error = 'This time slot is already booked. Please choose another time.';
        return false;
      }

      final appointmentId = const Uuid().v4();
      final appointment = Appointment(
        id: appointmentId,
        clientId: clientId,
        tailorId: tailorId,
        productId: productId,
        dateTime: dateTime,
        notes: notes,
        status: AppointmentStatus.pending,
        createdAt: DateTime.now(),
        measurements: measurements,
        referenceImages: referenceImages,
      );

      await _firestore
          .collection('appointments')
          .doc(appointmentId)
          .set(appointment.toJson());

      // Update local state if it matches our current view
      _appointments.add(appointment);
      _appointments.sort((a, b) => b.dateTime.compareTo(a.dateTime));
      
      return true;
    } catch (e) {
      _error = 'Failed to book appointment';
      debugPrint('Book appointment error: $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Update appointment status
  Future<bool> updateAppointmentStatus(
    String appointmentId,
    AppointmentStatus newStatus, {
    String? notes,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final updates = <String, dynamic>{
        'status': newStatus.toString(),
        'updatedAt': DateTime.now().toIso8601String(),
      };
      
      if (notes != null) {
        updates['notes'] = notes;
      }

      await _firestore
          .collection('appointments')
          .doc(appointmentId)
          .update(updates);

      final index = _appointments.indexWhere((appt) => appt.id == appointmentId);
      if (index != -1) {
        final appointment = _appointments[index];
        _appointments[index] = appointment.copyWith(
          status: newStatus,
          notes: notes ?? appointment.notes,
        );
      }
      return true;
    } catch (e) {
      _error = 'Failed to update appointment';
      debugPrint('Update appointment error: $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Cancel an appointment
  Future<bool> cancelAppointment(String appointmentId, {String? reason}) async {
    return await updateAppointmentStatus(
      appointmentId,
      AppointmentStatus.cancelled,
      notes: reason,
    );
  }

  // Reschedule an appointment
  Future<bool> rescheduleAppointment(
    String appointmentId,
    DateTime newDateTime,
  ) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final index = _appointments.indexWhere((appt) => appt.id == appointmentId);
      if (index == -1) {
        _error = 'Appointment not found';
        return false;
      }
      
      final currentAppointment = _appointments[index];
      
      // Check for conflicts
      final conflictQuery = await _firestore
          .collection('appointments')
          .where('tailorId', isEqualTo: currentAppointment.tailorId)
          .get();

      final hasConflict = conflictQuery.docs.any((doc) {
        if (doc.id == appointmentId) return false; // Ignore self
        if (doc.data()['status'] == AppointmentStatus.cancelled.toString()) return false;
        final existingDate = DateTime.parse(doc.data()['dateTime']);
        return existingDate.difference(newDateTime).abs() < const Duration(hours: 1);
      });

      if (hasConflict) {
        _error = 'This time slot is already booked. Please choose another time.';
        return false;
      }

      final updates = {
        'dateTime': newDateTime.toIso8601String(),
        'status': AppointmentStatus.pending.toString(), // Reset to pending
        'updatedAt': DateTime.now().toIso8601String(),
      };

      await _firestore
          .collection('appointments')
          .doc(appointmentId)
          .update(updates);

      _appointments[index] = currentAppointment.copyWith(
        dateTime: newDateTime,
        status: AppointmentStatus.pending,
      );
      
      // Re-sort
      _appointments.sort((a, b) => b.dateTime.compareTo(a.dateTime));
      
      return true;
    } catch (e) {
      _error = 'Failed to reschedule appointment';
      debugPrint('Reschedule appointment error: $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Get upcoming appointments
  List<Appointment> getUpcomingAppointments(String userId, {bool isTailor = false}) {
    final now = DateTime.now();
    return _appointments
        .where((appt) {
          final isUserInvolved = isTailor 
              ? appt.tailorId == userId 
              : appt.clientId == userId;
          
          return isUserInvolved &&
              appt.status != AppointmentStatus.cancelled &&
              appt.status != AppointmentStatus.completed &&
              appt.dateTime.isAfter(now);
        })
        .toList()
      ..sort((a, b) => a.dateTime.compareTo(b.dateTime));
  }

  // Get past appointments
  List<Appointment> getPastAppointments(String userId, {bool isTailor = false}) {
    final now = DateTime.now();
    return _appointments
        .where((appt) {
          final isUserInvolved = isTailor 
              ? appt.tailorId == userId 
              : appt.clientId == userId;
              
          return isUserInvolved &&
              (appt.status == AppointmentStatus.completed ||
                  appt.status == AppointmentStatus.cancelled ||
                  appt.dateTime.isBefore(now));
        })
        .toList()
      ..sort((a, b) => b.dateTime.compareTo(a.dateTime));
  }
}
