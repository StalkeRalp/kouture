import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../models/order.dart' as app_models;

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  bool _isInitialized = false;

  Future<void> initialize() async {
    if (_isInitialized) return;

    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initializationSettings =
        InitializationSettings(android: initializationSettingsAndroid);

    await flutterLocalNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        // Handle notification tap
        debugPrint('Notification tapped: ${response.payload}');
      },
    );

    _isInitialized = true;
  }

  Future<void> showOrderStatusNotification(app_models.Order order) async {
    // Determine message based on status (simplified)
    String title = 'Mise à jour de commande';
    String body = 'Votre commande a changé de statut.';

    switch (order.status) {
      case app_models.OrderStatus.pending:
        title = 'Commande reçue';
        body = 'Votre commande est en attente de confirmation.';
        break;
      case app_models.OrderStatus.confirmed:
        title = 'Commande confirmée !';
        body = 'Le couturier a validé votre commande.';
        break;
      case app_models.OrderStatus.inProgress:
        title = 'Au travail !';
        body = 'La confection de votre tenue a commencé.';
        break;
      case app_models.OrderStatus.fitting:
        title = 'Essayage prêt';
        body = 'Votre tenue est prête pour un essayage.';
        break;
      case app_models.OrderStatus.completed:
        title = 'Commande terminée 🎉';
        body = 'Votre tenue est terminée et prête à être livrée !';
        break;
      case app_models.OrderStatus.cancelled:
        title = 'Commande annulée';
        body = 'La commande a été annulée.';
        break;
    }

    const AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
      'order_updates',
      'Mises à jour de commande',
      channelDescription: 'Notifications pour le suivi des commandes',
      importance: Importance.max,
      priority: Priority.high,
      showWhen: true,
      color: Color(0xFFD4AF37), // Gold
    );

    const NotificationDetails platformChannelSpecifics =
        NotificationDetails(android: androidPlatformChannelSpecifics);

    await flutterLocalNotificationsPlugin.show(
      order.id.hashCode, // Unique ID per order
      title,
      body,
      platformChannelSpecifics,
      payload: order.id,
    );
  }
}
