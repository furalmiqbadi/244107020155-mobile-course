import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

const betaMonitoring = bool.fromEnvironment('BETA_MONITORING');
const _useFirebase = bool.fromEnvironment('BETA_FIREBASE');
bool _firebaseReady = false;

// Siapkan Firebase hanya pada build beta yang dikonfigurasi.
Future<void> initializeBetaMonitoring() async {
  if (!betaMonitoring || !_useFirebase) return;
  try {
    await Firebase.initializeApp();
    await FirebaseAnalytics.instance.setAnalyticsCollectionEnabled(true);
    await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(true);
    _firebaseReady = true;
  } catch (_) {
    debugPrint('Week 14: Firebase tidak tersedia.');
  }
}

// Catat sinyal uji tanpa data pengguna.
Future<String> recordBetaSignal({required bool nonFatal}) async {
  final signal = nonFatal ? 'beta_test_nonfatal' : 'beta_feedback_sent';
  if (!_firebaseReady) {
    debugPrint('Week 14 lokal: $signal');
    return 'Demo lokal: $signal dicatat di log perangkat.';
  }

  try {
    if (nonFatal) {
      await FirebaseCrashlytics.instance.recordError(
        StateError(signal),
        StackTrace.current,
        fatal: false,
      );
    } else {
      await FirebaseAnalytics.instance.logEvent(name: signal);
    }
    return 'Diteruskan ke Firebase SDK: $signal';
  } catch (_) {
    return 'Gagal mencatat $signal. Coba lagi.';
  }
}
