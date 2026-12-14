import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:capstone_tupaz/data/dummy_data.dart';
import 'package:capstone_tupaz/models/target.dart';
import 'package:capstone_tupaz/services/review_service.dart';

class TargetService {
  static List<Target> targets = List<Target>.from(dummyTargets);

  static Future<List<Target>> getTargets() async {
    try {
      final response = await http.get(ReviewService.url('targets.json'));
      if (response.statusCode >= 400) {
        return targets;
      }
      if (response.body == 'null') {
        await _seedDefaults();
        return targets;
      }
      final Map<String, dynamic> data = json.decode(response.body);
      final loaded = <Target>[];
      data.forEach((id, value) {
        loaded.add(Target.fromMap(id, value as Map<String, dynamic>));
      });
      if (loaded.isNotEmpty) {
        targets = loaded;
      }
      return targets;
    } catch (_) {
      return targets;
    }
  }

  static Future<void> _seedDefaults() async {
    final Map<String, dynamic> seedMap = {
      for (final t in dummyTargets) t.id: t.toMap(),
    };
    await http.put(
      ReviewService.url('targets.json'),
      headers: ReviewService.headers,
      body: json.encode(seedMap),
    );
    targets = List<Target>.from(dummyTargets);
  }

  static Future<Target> addTarget({
    required String name,
    required TargetType type,
    required String subtitle,
  }) async {
    final draft = Target(
      id: '',
      name: name.trim(),
      type: type,
      subtitle: subtitle.trim(),
    );
    final response = await http.post(
      ReviewService.url('targets.json'),
      headers: ReviewService.headers,
      body: json.encode(draft.toMap()),
    );
    if (response.statusCode >= 400) {
      throw Exception('Could not add target');
    }
    final newId = json.decode(response.body)['name'] as String;
    final created = Target(
      id: newId,
      name: draft.name,
      type: draft.type,
      subtitle: draft.subtitle,
    );
    targets = [...targets, created];
    return created;
  }

  static Future<void> updateTarget(Target updated) async {
    final response = await http.patch(
      ReviewService.url('targets/${updated.id}.json'),
      headers: ReviewService.headers,
      body: json.encode(updated.toMap()),
    );
    if (response.statusCode >= 400) {
      throw Exception('Could not update target');
    }
    targets = [
      for (final t in targets)
        if (t.id == updated.id) updated else t,
    ];
  }

  static Future<void> deleteTarget(String id) async {
    final response = await http.delete(ReviewService.url('targets/$id.json'));
    if (response.statusCode >= 400) {
      throw Exception('Could not delete target');
    }
    targets = targets.where((t) => t.id != id).toList();
  }
}
