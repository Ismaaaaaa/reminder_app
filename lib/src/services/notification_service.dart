import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// Programa notificaciones locales a partir de los recordatorios guardados en
/// users/{uid}/recordatorios  (campos: titulo, descripcion, fecha, completado)
class NotificationService {
  NotificationService._();
  static final instance = NotificationService._();

  final _plugin = FlutterLocalNotificationsPlugin();
  StreamSubscription? _authSub;
  StreamSubscription? _dataSub;
  bool _exactas = false;
  Future<void> _cola = Future.value();

  Future<void> init() async {
    tzdata.initializeTimeZones();

    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_notification'),
        iOS: DarwinInitializationSettings(),
      ),
    );

    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (android != null) {
      await android.requestNotificationsPermission();
      await android.requestExactAlarmsPermission();
      _exactas = await android.canScheduleExactNotifications() ?? false;
    }

    // Escucha los recordatorios del usuario que haya iniciado sesión
    _authSub = FirebaseAuth.instance.authStateChanges().listen((user) async {
      await _dataSub?.cancel();
      if (user == null) {
        _cola = _cola.then((_) => _plugin.cancelAll());
        return;
      }
      _dataSub = FirebaseFirestore.instance
          .collection('tasks')
          .where('userId', isEqualTo: user.uid)
          .snapshots()
          .listen((snap) {
        _cola = _cola
            .then((_) => _reprogramar(snap.docs))
            .catchError((e) => print('Error al programar: $e'));
      }, onError: (e) => print('Error al leer tareas: $e'));
    });
  }

  Future<void> _reprogramar(
      List<QueryDocumentSnapshot<Map<String, dynamic>>> docs) async {
    await _plugin.cancelAllPendingNotifications();

    final ahora = DateTime.now();
    final futuros = docs.where((d) {
      final fecha = d.data()['dueDate'];
      return fecha is Timestamp && fecha.toDate().isAfter(ahora);
    }).toList()
      ..sort((a, b) => (a.data()['dueDate'] as Timestamp)
          .compareTo(b.data()['dueDate'] as Timestamp));

    // iOS solo admite 64 notificaciones pendientes
    for (final doc in futuros.take(64)) {
      final data = doc.data();
      await _plugin.zonedSchedule(
        id: _idDe(doc.id),
        title: data['title'] as String? ?? 'Recordatorio',
        body: data['description'] as String?,
        // Para avisos de una sola vez basta con el instante en UTC
        scheduledDate:
            tz.TZDateTime.from((data['dueDate'] as Timestamp).toDate(), tz.UTC),
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            'recordatorios',
            'Recordatorios',
            importance: Importance.max,
            priority: Priority.high,
          ),
          iOS: DarwinNotificationDetails(),
        ),
        androidScheduleMode: _exactas
            ? AndroidScheduleMode.exactAllowWhileIdle
            : AndroidScheduleMode.inexactAllowWhileIdle,
      );
    }
  }

  /// Convierte el id del documento en un entero estable de 31 bits
  int _idDe(String docId) =>
      docId.codeUnits.fold(0, (h, c) => (h * 31 + c) & 0x7fffffff);

  Future<void> dispose() async {
    await _authSub?.cancel();
    await _dataSub?.cancel();
  }
}
