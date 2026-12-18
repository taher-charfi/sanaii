import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'models/models.dart';
import 'repositories/stockage.dart';
import 'screens/coquille.dart';
import 'l10n/traductions.dart';
import 'services/app_state.dart';
import 'services/firebase_service.dart';
import 'services/services.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting();
  SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.dark
      .copyWith(statusBarColor: Colors.transparent));
  final app = AppState(await StockageLocal.ouvrir(),
      emetteur: kIsWeb ? null : await NotificationsLocales.ouvrir(),
      distant: await ServiceFirebase.ouvrir())
    ..demarrerPlanificateur();
  app.surErreur = (m) => _messages.currentState
    ?..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(traduire(app.langue, m))));
  runApp(Sanai3iApp(app));
}

final _messages = GlobalKey<ScaffoldMessengerState>();

class Sanai3iApp extends StatelessWidget {
  const Sanai3iApp(this.app, {super.key});
  final AppState app;

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider.value(
        value: app,
        child: Selector<AppState, Langue>(
          selector: (_, a) => a.langue,
          builder: (context, langue, _) => MaterialApp(
            // La langue ne change que depuis les onglets : tout est reconstruit.
            key: ValueKey(langue),
            scaffoldMessengerKey: _messages,
            title: 'Sanaï3i',
            debugShowCheckedModeBanner: false,
            theme: themeSanai3i(),
            locale: Locale(langue.name),
            supportedLocales: const [Locale('fr'), Locale('ar')],
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            home: const Coquille(),
          ),
        ),
      );
}

/// Notifications du téléphone, émises tant que l'application tourne.
class NotificationsLocales implements Emetteur {
  NotificationsLocales._(this._plugin);
  final FlutterLocalNotificationsPlugin _plugin;
  int _id = 0;

  static Future<NotificationsLocales?> ouvrir() async {
    try {
      final p = FlutterLocalNotificationsPlugin();
      await p.initialize(
          settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_notification'),
        iOS: DarwinInitializationSettings(
            requestAlertPermission: false,
            requestBadgePermission: false,
            requestSoundPermission: false),
      ));
      return NotificationsLocales._(p);
    } catch (e) {
      debugPrint('Notifications indisponibles : $e');
      return null;
    }
  }

  @override
  Future<void> emettre(String titre, String corps) async {
    try {
      // La permission n'est demandée qu'au premier message utile.
      await _plugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();
      await _plugin
          .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin>()
          ?.requestPermissions(alert: true, sound: true);
      await _plugin.show(
        id: _id++,
        title: titre,
        body: corps,
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails('sanai3i', 'Sanaï3i',
              importance: Importance.high, priority: Priority.high),
          iOS: DarwinNotificationDetails(),
        ),
      );
    } catch (e) {
      debugPrint('Notification non affichée : $e');
    }
  }
}
