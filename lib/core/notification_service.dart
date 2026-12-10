import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  static final Set<String> _cashWithdrawalNotificationsInFlight = {};
  static final Set<String> _overspendNotificationsInFlight = {};

  static Future<void> initialize() async {
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    await _plugin.initialize(
      const InitializationSettings(android: androidInit),
    );

    const channel = AndroidNotificationChannel(
      'spend_alerts',
      'Spending Alerts',
      description: 'Alerts when your daily spending exceeds your limit',
      importance: Importance.high,
    );
    await _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(channel);
  }

  static Future<void> showOverspendAlert({
    required String userId,
    required double total,
    required int limit,
  }) async {
    final now = DateTime.now();
    final dayKey =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    final storageKey = 'overspend_observed_total_$userId';
    final inFlightKey = '$userId:$dayKey';
    if (!_overspendNotificationsInFlight.add(inFlightKey)) return;

    try {
      final prefs = await SharedPreferences.getInstance();
      final currentTotal = total.toStringAsFixed(2);
      final previousRecord = prefs.getString(storageKey)?.split('|');
      String? previousTotal;
      if (previousRecord != null &&
          previousRecord.length == 2 &&
          previousRecord[0] == dayKey) {
        previousTotal = previousRecord[1];
      }

      if (previousTotal != currentTotal && total > limit) {
        const androidDetails = AndroidNotificationDetails(
          'spend_alerts',
          'Spending Alerts',
          importance: Importance.high,
          priority: Priority.high,
        );
        await _plugin.show(
          1001,
          "You've exceeded your daily limit",
          "Today's spending is Rs. ${total.toStringAsFixed(0)}, over your Rs. $limit limit.",
          const NotificationDetails(android: androidDetails),
        );
      }

      if (previousTotal != currentTotal) {
        await prefs.setString(storageKey, '$dayKey|$currentTotal');
      }
    } finally {
      _overspendNotificationsInFlight.remove(inFlightKey);
    }
  }

  static Future<void> showCashWithdrawalReminder({
    required String userId,
    required String smsHash,
  }) async {
    final key = '$userId:$smsHash';
    if (!_cashWithdrawalNotificationsInFlight.add(key)) return;

    try {
      final prefs = await SharedPreferences.getInstance();
      final storageKey = 'atm_reminder_hashes_$userId';
      final notifiedHashes = prefs.getStringList(storageKey) ?? [];
      if (notifiedHashes.contains(smsHash)) return;

      await prefs.setStringList(storageKey, [...notifiedHashes, smsHash]);
      const details = NotificationDetails(
        android: AndroidNotificationDetails(
          'spend_alerts',
          'Spending Alerts',
          importance: Importance.high,
          priority: Priority.high,
        ),
      );
      await _plugin.show(
        smsHash.hashCode & 0x7fffffff,
        'Cash withdrawal detected',
        'Remember to track your cash spending as you spend it.',
        details,
      );
    } finally {
      _cashWithdrawalNotificationsInFlight.remove(key);
    }
  }
}
