import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/mardat_models.dart';

class MardatRepository {
  static const String catalogAssetPath = 'assets/data/mardat.json';

  Future<MardatCatalog> loadCatalog() async {
    final rawJson = await rootBundle.loadString(catalogAssetPath);
    final decoded = jsonDecode(rawJson) as Map<String, dynamic>;

    final sections = (decoded['sections'] as List<dynamic>)
        .map((e) => RiteSection.fromJson(e as Map<String, dynamic>))
        .toList(growable: false);

    final items = (decoded['items'] as List<dynamic>)
        .map((e) => ChantItem.fromJson(e as Map<String, dynamic>))
        .toList(growable: false);

    final topics = (decoded['topics'] as List<dynamic>)
        .map((e) => GuideTopic.fromJson(e as Map<String, dynamic>))
        .toList(growable: false);

    Set<String> availableAssets = const {};
    try {
      final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
      availableAssets = manifest.listAssets().toSet();
    } catch (_) {
      // Fallback for test environments without a generated AssetManifest.
      availableAssets = {
        for (final it in items) it.assetPath,
        for (final t in topics) t.assetPath,
      };
    }

    return MardatCatalog(
      sections: sections,
      items: items,
      topics: topics,
      availableAssets: availableAssets,
    );
  }
}
