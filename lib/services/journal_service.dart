import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class JournalService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<void> saveAiTriageToJournal({
    required int score,
    required String statusLabel,
    required String description,
    required List<String> findings,
    required String selfCareAdvice,
  }) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw Exception('Pengguna belum login. Silakan login terlebih dahulu.');
    }

    // Tentukan label mood otomatis berdasarkan skor ketegangan
    String moodLabel = 'Tenang 😌';
    if (score >= 75) {
      moodLabel = 'Kewalahan 😥';
    } else if (score >= 40) {
      moodLabel = 'Perlu Jeda 😐';
    }

    // Ambil maksimal 2 temuan utama sebagai hashtag
    final tags = findings
        .take(2)
        .map((f) => '#${f.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '')}')
        .where((t) => t.length > 1)
        .toList();

    if (tags.isEmpty) {
      tags.add('#AITriage');
    }

    await _firestore
        .collection('users')
        .doc(user.uid)
        .collection('journals')
        .add({
          'title': 'Hasil AI Triage: ${statusLabel.split('•').first.trim()}',
          'content': description,
          'mood': moodLabel,
          'score': score,
          'statusLabel': statusLabel,
          'findings': findings,
          'selfCareAdvice': selfCareAdvice,
          'tags': tags,
          'category': 'Refleksi',
          'source': 'ai_triage',
          'createdAt': FieldValue.serverTimestamp(),
        });
  }

  Stream<List> getJournalsStream() {
    final user = _auth.currentUser;
    if (user == null) {
      return Stream.value([]);
    }

    return _firestore
        .collection('users')
        .doc(user.uid)
        .collection('journals')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            final data = doc.data();
            return {'id': doc.id, ...data};
          }).toList();
        });
  }
}
