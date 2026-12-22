import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'storage_service.dart';

/// Bidirectional sync between local Hive boxes and Cloud Firestore under /users/{uid}.
class CloudSyncService {
  static bool get _canSync => Firebase.apps.isNotEmpty;

  static Map<String, Box> get _syncBoxes => {
        'txns': StorageService.txnsBox,
        'debts': StorageService.debtsBox,
        'savings': StorageService.savingsBox,
        'budgets': StorageService.budgetsBox,
        'baki': StorageService.bakiBox,
        'notes': StorageService.notesBox,
        'tasks': StorageService.tasksBox,
      };

  static Future<void> syncUpAll(String uid) async {
    if (!_canSync) return;
    final userDoc = FirebaseFirestore.instance.collection('users').doc(uid);
    await userDoc.set({
      'name': StorageService.userName,
      'email': StorageService.userEmail,
      'currency': StorageService.currency,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    for (final entry in _syncBoxes.entries) {
      final colRef = userDoc.collection(entry.key);
      final box = entry.value;
      final batch = FirebaseFirestore.instance.batch();
      int ops = 0;

      for (final mapEntry in box.toMap().entries) {
        final docId = _sanitizeDocId(mapEntry.key.toString());
        final data = Map<String, dynamic>.from(mapEntry.value as Map);
        batch.set(colRef.doc(docId), data, SetOptions(merge: true));
        ops++;
        if (ops >= 400) {
          await batch.commit();
          ops = 0;
        }
      }
      if (ops > 0) {
        await batch.commit();
      }
    }
  }

  static Future<void> syncDownAll(String uid) async {
    if (!_canSync) return;
    final userDoc = FirebaseFirestore.instance.collection('users').doc(uid);
    final profileSnap = await userDoc.get();
    if (profileSnap.exists) {
      final data = profileSnap.data();
      if (data != null) {
        if ((data['name'] ?? '').toString().isNotEmpty) {
          StorageService.userName = data['name'].toString();
        }
        if ((data['currency'] ?? '').toString().isNotEmpty) {
          StorageService.currency = data['currency'].toString();
        }
      }
    }

    for (final entry in _syncBoxes.entries) {
      final snap = await userDoc.collection(entry.key).get();
      final box = entry.value;
      for (final doc in snap.docs) {
        await box.put(doc.id, doc.data());
      }
    }
  }

  static String _sanitizeDocId(String raw) {
    return raw.replaceAll('/', '_');
  }
}
