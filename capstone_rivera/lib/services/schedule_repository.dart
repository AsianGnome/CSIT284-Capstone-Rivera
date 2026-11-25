import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/class_session.dart';
import 'firebase_config.dart';

/// All Firebase Realtime Database (REST) calls live here.
/// Create = POST, Read = GET, Update = PUT, Delete = DELETE.
class ScheduleRepository {
  static const _timeout = Duration(seconds: 10);

  Uri _uri(String path) => Uri.parse('$firebaseDatabaseUrl/$path.json');

  void _check(http.Response res) {
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception('Firebase error ${res.statusCode}: ${res.body}');
    }
  }

  // READ
  Future<List<ClassSession>> fetchAll() async {
    final res = await http.get(_uri('classes')).timeout(_timeout);
    _check(res);
    final body = jsonDecode(res.body);
    if (body is! Map) return [];
    return body.entries
        .map((e) => ClassSession.fromJson(
            e.key as String, Map<String, dynamic>.from(e.value as Map)))
        .toList();
  }

  // CREATE
  Future<String> create(ClassSession s) async {
    final res = await http
        .post(_uri('classes'), body: jsonEncode(s.toJson()))
        .timeout(_timeout);
    _check(res);
    return (jsonDecode(res.body) as Map)['name'] as String;
  }

  // UPDATE
  Future<void> update(ClassSession s) async {
    final res = await http
        .put(_uri('classes/${s.id}'), body: jsonEncode(s.toJson()))
        .timeout(_timeout);
    _check(res);
  }

  // DELETE
  Future<void> delete(String id) async {
    final res = await http.delete(_uri('classes/$id')).timeout(_timeout);
    _check(res);
  }
}