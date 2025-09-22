import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:myislamicglossary/auth/auth_service.dart';

class GlossaryDatabase {
  final _table = Supabase.instance.client.from('glossary');
  final _auth = AuthService();

  Future<void> createWord(String term, String meaning) async {
    final uid = _auth.getCurrentUserUID();
    await _table.insert({
      'term': term,
      'meaning': meaning,
      'is_favorite': false,
      'uid': uid,
    });
  }

  Stream<List<Map<String, dynamic>>> streamWords() {
    final uid = _auth.getCurrentUserUID();
    if (uid == null) {
      return Stream<List<Map<String, dynamic>>>.value(<Map<String, dynamic>>[]);
    }
    return _table.stream(primaryKey: ['id']).eq('uid', uid).map((rows) {
      return List<Map<String, dynamic>>.from(rows);
    });
  }

  Future<void> updateWord(dynamic id, String term, String meaning) async {
    await _table.update({'term': term, 'meaning': meaning}).eq('id', id);
  }

  Future<void> updateFavorite(dynamic id, bool fav) async {
    await _table.update({'is_favorite': fav}).eq('id', id);
  }

  Future<void> deleteWord(dynamic id) async {
    await _table.delete().eq('id', id);
  }
}
