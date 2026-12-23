import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/xopoc_models.dart';

/// Offline cached loader for the 9 xopoc JSON files bundled in assets/data/xopoc/.
class XopocRepository {
  static const _base = 'assets/data/xopoc';

  List<DictionaryEntry>? _dictionary;
  List<EncyclopediaTopic>? _encyclopedia;
  List<PassionDay>? _passionWeek;
  List<AbsolemodyBook>? _absolemody;
  List<ChurchService>? _services;
  DailyBundle? _daily;

  Future<DailyBundle> loadDailyBundle() async {
    if (_daily != null) return _daily!;
    final results = await Future.wait([
      rootBundle.loadString('$_base/synaxarium.json'),
      rootBundle.loadString('$_base/defnar.json'),
      rootBundle.loadString('$_base/verses.json'),
      rootBundle.loadString('$_base/sayings.json'),
    ]);

    final synList =
        ((jsonDecode(results[0]) as Map<String, dynamic>)['items'] as List)
            .map((e) => DailyBookEntry.fromJson(e as Map<String, dynamic>))
            .toList(growable: false);
    final defList =
        ((jsonDecode(results[1]) as Map<String, dynamic>)['items'] as List)
            .map((e) => DailyBookEntry.fromJson(e as Map<String, dynamic>))
            .toList(growable: false);
    final verses =
        ((jsonDecode(results[2]) as Map<String, dynamic>)['items'] as List)
            .map((e) => e.toString().trim())
            .where((e) => e.isNotEmpty)
            .toList(growable: false);
    final sayings =
        ((jsonDecode(results[3]) as Map<String, dynamic>)['items'] as List)
            .map((e) => FatherSaying.fromJson(e as Map<String, dynamic>))
            .toList(growable: false);

    _daily = DailyBundle(
      synaxarium: synList,
      synaxariumByCode: {for (final s in synList) s.code: s},
      defnar: defList,
      defnarByCode: {for (final d in defList) d.code: d},
      verses: verses,
      sayings: sayings,
    );
    return _daily!;
  }

  Future<List<DictionaryEntry>> loadDictionary() async {
    if (_dictionary != null) return _dictionary!;
    final raw = await rootBundle.loadString('$_base/dictionary.json');
    final list = (jsonDecode(raw) as Map<String, dynamic>)['items'] as List;
    _dictionary = list
        .map((e) => DictionaryEntry.fromJson(e as Map<String, dynamic>))
        .toList(growable: false);
    return _dictionary!;
  }

  Future<List<EncyclopediaTopic>> loadEncyclopedia() async {
    if (_encyclopedia != null) return _encyclopedia!;
    final raw = await rootBundle.loadString('$_base/encyclopedia.json');
    final list = (jsonDecode(raw) as Map<String, dynamic>)['topics'] as List;
    _encyclopedia = list
        .map((e) => EncyclopediaTopic.fromJson(e as Map<String, dynamic>))
        .toList(growable: false);
    return _encyclopedia!;
  }

  Future<List<PassionDay>> loadPassionWeek() async {
    if (_passionWeek != null) return _passionWeek!;
    final raw = await rootBundle.loadString('$_base/passion_week.json');
    final list = (jsonDecode(raw) as Map<String, dynamic>)['days'] as List;
    _passionWeek = list
        .map((e) => PassionDay.fromJson(e as Map<String, dynamic>))
        .toList(growable: false);
    return _passionWeek!;
  }

  Future<List<AbsolemodyBook>> loadAbsolemody() async {
    if (_absolemody != null) return _absolemody!;
    final raw = await rootBundle.loadString('$_base/absolemody.json');
    final list = (jsonDecode(raw) as Map<String, dynamic>)['books'] as List;
    _absolemody = list
        .map((e) => AbsolemodyBook.fromJson(e as Map<String, dynamic>))
        .toList(growable: false);
    return _absolemody!;
  }

  Future<List<ChurchService>> loadServices() async {
    if (_services != null) return _services!;
    final raw = await rootBundle.loadString('$_base/services.json');
    final list = (jsonDecode(raw) as Map<String, dynamic>)['services'] as List;
    _services = list
        .map((e) => ChurchService.fromJson(e as Map<String, dynamic>))
        .toList(growable: false);
    return _services!;
  }
}
