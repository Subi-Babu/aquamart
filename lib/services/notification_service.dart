import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../core/config/app_config.dart';

class AppNotificationItem {
  const AppNotificationItem({
    required this.id,
    required this.title,
    required this.body,
    required this.channel,
    required this.timestamp,
  });

  final String id;
  final String title;
  final String body;
  final String channel; // 'FCM Push' | 'EmailJS' | 'TextBee SMS'
  final DateTime timestamp;
}

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final ValueNotifier<List<AppNotificationItem>> notifications =
      ValueNotifier<List<AppNotificationItem>>([]);

  void recordLocalAlert({
    required String title,
    required String body,
    required String channel,
  }) {
    final item = AppNotificationItem(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: title,
      body: body,
      channel: channel,
      timestamp: DateTime.now(),
    );
    notifications.value = [item, ...notifications.value].take(30).toList();
  }

  Future<void> sendOrderAlerts({
    required String orderId,
    required String customerName,
    required String email,
    required String phone,
    required double totalAmount,
    required String orderType,
  }) async {
    final formattedTotal = '₹${totalAmount.toStringAsFixed(0)}';
    final label = orderType == 'dealer_bulk' ? 'Bulk Dealer Order' : 'Order';

    recordLocalAlert(
      title: '$label Confirmed ($orderId)',
      body: 'Payment of $formattedTotal received. Live sync active with AquaMart Admin.',
      channel: 'FCM Push',
    );

    await Future.wait([
      _sendEmailJs(
        toEmail: email,
        toName: customerName,
        subject: 'AquaMart $label Confirmed — $orderId',
        message:
            'Hi $customerName, your $label ($orderId) for $formattedTotal has been placed successfully.',
      ),
      _sendTextBeeSms(
        phone: phone,
        message:
            'AquaMart: Your $label $orderId ($formattedTotal) is confirmed! Track live in app.',
      ),
    ]);
  }

  Future<void> _sendEmailJs({
    required String toEmail,
    required String toName,
    required String subject,
    required String message,
  }) async {
    if (toEmail.isEmpty) return;
    if (!AppConfig.hasEmailJsConfig) {
      recordLocalAlert(
        title: 'Email Receipt Queued ($toEmail)',
        body: '$subject — Configure EmailJS IDs in AppConfig for live SMTP dispatch.',
        channel: 'EmailJS',
      );
      return;
    }

    try {
      final response = await http.post(
        Uri.parse('https://api.emailjs.com/api/v1.0/email/send'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'service_id': AppConfig.emailJsServiceId,
          'template_id': AppConfig.emailJsTemplateId,
          'user_id': AppConfig.emailJsPublicKey,
          'template_params': {
            'to_email': toEmail,
            'to_name': toName,
            'subject': subject,
            'message': message,
          },
        }),
      );
      recordLocalAlert(
        title: response.statusCode == 200
            ? 'Email Sent to $toEmail'
            : 'Email Dispatch (${response.statusCode})',
        body: subject,
        channel: 'EmailJS',
      );
    } catch (e) {
      debugPrint('EmailJS error: $e');
    }
  }

  Future<void> _sendTextBeeSms({
    required String phone,
    required String message,
  }) async {
    final cleaned = phone.trim();
    if (cleaned.isEmpty) return;

    if (!AppConfig.hasTextBeeConfig) {
      recordLocalAlert(
        title: 'SMS Confirmation ($cleaned)',
        body: '$message (Add TextBee key in AppConfig for live carrier SMS)',
        channel: 'TextBee SMS',
      );
      return;
    }

    try {
      final uri = Uri.parse(
        'https://api.textbee.dev/api/v1/gateway/devices/${AppConfig.textBeeDeviceId}/send-sms',
      );
      final response = await http.post(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'x-api-key': AppConfig.textBeeApiKey,
        },
        body: jsonEncode({
          'recipients': [cleaned],
          'message': message,
        }),
      );
      recordLocalAlert(
        title: response.statusCode >= 200 && response.statusCode < 300
            ? 'SMS Delivered to $cleaned'
            : 'SMS Status (${response.statusCode})',
        body: message,
        channel: 'TextBee SMS',
      );
    } catch (e) {
      debugPrint('TextBee SMS error: $e');
    }
  }
}
