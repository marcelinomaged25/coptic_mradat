class DictionaryEntry {
  const DictionaryEntry({
    required this.term,
    required this.definition,
    required this.termLower,
    required this.defLower,
  });

  final String term;
  final String definition;
  final String termLower;
  final String defLower;

  String get firstLetter {
    final trimmed = term.trim();
    if (trimmed.isEmpty) return '#';
    final ch = trimmed[0];
    // Normalize alef variants to أ for alphabet rail jumping
    if (ch == 'ا' || ch == 'إ' || ch == 'آ') return 'أ';
    return ch;
  }

  factory DictionaryEntry.fromJson(Map<String, dynamic> json) {
    final t = (json['term'] as String? ?? '').trim();
    final d = (json['def'] as String? ?? '').trim();
    return DictionaryEntry(
      term: t,
      definition: d,
      termLower: t.toLowerCase(),
      defLower: d.toLowerCase(),
    );
  }
}

class EncyclopediaEntry {
  const EncyclopediaEntry({required this.title, required this.body});
  final String title;
  final String body;

  bool get hasContent => body.trim().isNotEmpty;

  factory EncyclopediaEntry.fromJson(Map<String, dynamic> json) {
    return EncyclopediaEntry(
      title: (json['title'] as String? ?? '').trim(),
      body: (json['body'] as String? ?? '').trim(),
    );
  }
}

class EncyclopediaTopic {
  const EncyclopediaTopic({
    required this.id,
    required this.title,
    required this.entries,
  });

  final String id;
  final String title;
  final List<EncyclopediaEntry> entries;

  List<EncyclopediaEntry> get nonEmptyEntries =>
      entries.where((e) => e.hasContent).toList(growable: false);

  factory EncyclopediaTopic.fromJson(Map<String, dynamic> json) {
    return EncyclopediaTopic(
      id: json['id'] as String? ?? '',
      title: (json['title'] as String? ?? '').trim(),
      entries: (json['items'] as List<dynamic>? ?? const [])
          .map((e) => EncyclopediaEntry.fromJson(e as Map<String, dynamic>))
          .toList(growable: false),
    );
  }
}

class PassionItem {
  const PassionItem({
    required this.hourCode,
    required this.hourTitle,
    required this.title,
    required this.body,
    required this.audio,
  });

  final String hourCode;
  final String hourTitle;
  final String title;
  final String body;
  final String audio;

  static String resolveHourTitle(String code) {
    final c = code.toLowerCase();
    if (c.contains('6theif')) return 'اللص اليمين (السادسة)';
    if (c.contains('_1st_')) return 'الساعة الأولى';
    if (c.contains('_3rd_')) return 'الساعة الثالثة';
    if (c.contains('_6th_')) return 'الساعة السادسة';
    if (c.contains('_9th_')) return 'الساعة التاسعة';
    if (c.contains('_11th_')) return 'الساعة الحادية عشر';
    if (c.contains('_12th_')) return 'الساعة الثانية عشر';
    if (c.contains('lakan')) return 'صلاة اللقان';
    if (c.contains('kodas')) return 'القداس الإلهي';
    if (c.contains('torohat')) return 'الطروحات';
    if (c.contains('telba')) return 'الطلبة والختام';
    return 'قراءات الساعة';
  }

  factory PassionItem.fromJson(Map<String, dynamic> json) {
    final hCode = json['hour'] as String? ?? '';
    return PassionItem(
      hourCode: hCode,
      hourTitle: resolveHourTitle(hCode),
      title: (json['title'] as String? ?? '').trim(),
      body: (json['body'] as String? ?? '').trim(),
      audio: (json['audio'] as String? ?? '').trim(),
    );
  }
}

class PassionHourGroup {
  const PassionHourGroup({
    required this.hourCode,
    required this.title,
    required this.items,
  });

  final String hourCode;
  final String title;
  final List<PassionItem> items;
}

class PassionDay {
  const PassionDay({
    required this.id,
    required this.title,
    required this.items,
  });

  final String id;
  final String title;
  final List<PassionItem> items;

  List<PassionHourGroup> get hourGroups {
    final map = <String, List<PassionItem>>{};
    final order = <String>[];
    for (final item in items) {
      if (!map.containsKey(item.hourCode)) {
        map[item.hourCode] = [];
        order.add(item.hourCode);
      }
      map[item.hourCode]!.add(item);
    }
    return [
      for (final code in order)
        PassionHourGroup(
          hourCode: code,
          title: PassionItem.resolveHourTitle(code),
          items: map[code]!,
        ),
    ];
  }

  factory PassionDay.fromJson(Map<String, dynamic> json) {
    return PassionDay(
      id: json['id'] as String? ?? '',
      title: (json['title'] as String? ?? '').trim(),
      items: (json['items'] as List<dynamic>? ?? const [])
          .map((e) => PassionItem.fromJson(e as Map<String, dynamic>))
          .toList(growable: false),
    );
  }
}

class AbsolemodyItem {
  const AbsolemodyItem({
    required this.title,
    required this.body,
    required this.coptic,
    required this.note,
  });

  final String title;
  final String body;
  final String coptic;
  final String note;

  factory AbsolemodyItem.fromJson(Map<String, dynamic> json) {
    return AbsolemodyItem(
      title: (json['title'] as String? ?? '').trim(),
      body: (json['body'] as String? ?? '').trim(),
      coptic: (json['coptic'] as String? ?? '').trim(),
      note: (json['note'] as String? ?? '').trim(),
    );
  }
}

class AbsolemodyDay {
  const AbsolemodyDay({
    required this.id,
    required this.title,
    required this.items,
  });

  final String id;
  final String title;
  final List<AbsolemodyItem> items;

  static String resolveDayTitle(String id, String? rawTitle) {
    if (rawTitle != null && rawTitle.trim().isNotEmpty) return rawTitle.trim();
    final lower = id.toLowerCase();
    if (lower.contains('_sun_')) return 'تسبحة يوم الأحد';
    if (lower.contains('_mon_')) return 'تسبحة يوم الاثنين';
    if (lower.contains('_tue_')) return 'تسبحة يوم الثلاثاء';
    if (lower.contains('_wed_')) return 'تسبحة يوم الأربعاء';
    if (lower.contains('_thu_')) return 'تسبحة يوم الخميس';
    if (lower.contains('_fri_')) return 'تسبحة يوم الجمعة';
    if (lower.contains('_sat_')) return 'تسبحة يوم السبت';
    if (lower == 'misc_zog_saints') return 'ذكصولوجيات القديسين';
    if (lower == 'misc_zog_occ') return 'ذكصولوجيات المناسبات';
    if (lower == 'misc_tawze3') return 'ألحان التوزيع';
    if (lower == 'pray_mid1_menu') return 'نصف الليل — الخدمة الأولى';
    if (lower == 'pray_mid2_menu') return 'نصف الليل — الخدمة الثانية';
    if (lower == 'pray_mid3_menu') return 'نصف الليل — الخدمة الثالثة';
    return id;
  }

  factory AbsolemodyDay.fromJson(Map<String, dynamic> json) {
    final id = json['id'] as String? ?? '';
    return AbsolemodyDay(
      id: id,
      title: resolveDayTitle(id, json['title'] as String?),
      items: (json['items'] as List<dynamic>? ?? const [])
          .map((e) => AbsolemodyItem.fromJson(e as Map<String, dynamic>))
          .toList(growable: false),
    );
  }
}

class AbsolemodyBook {
  const AbsolemodyBook({
    required this.id,
    required this.title,
    required this.days,
  });

  final String id;
  final String title;
  final List<AbsolemodyDay> days;

  int get totalItems => days.fold<int>(0, (s, d) => s + d.items.length);

  factory AbsolemodyBook.fromJson(Map<String, dynamic> json) {
    return AbsolemodyBook(
      id: json['id'] as String? ?? '',
      title: (json['title'] as String? ?? '').trim(),
      days: (json['days'] as List<dynamic>? ?? const [])
          .map((e) => AbsolemodyDay.fromJson(e as Map<String, dynamic>))
          .toList(growable: false),
    );
  }
}

class ServicePart {
  const ServicePart({required this.title, required this.body});
  final String title;
  final String body;

  factory ServicePart.fromJson(Map<String, dynamic> json) {
    return ServicePart(
      title: (json['title'] as String? ?? '').trim(),
      body: (json['body'] as String? ?? '').trim(),
    );
  }
}

class ChurchService {
  const ChurchService({
    required this.id,
    required this.title,
    required this.parts,
  });

  final String id;
  final String title;
  final List<ServicePart> parts;

  factory ChurchService.fromJson(Map<String, dynamic> json) {
    return ChurchService(
      id: json['id'] as String? ?? '',
      title: (json['title'] as String? ?? '').trim(),
      parts: (json['items'] as List<dynamic>? ?? const [])
          .map((e) => ServicePart.fromJson(e as Map<String, dynamic>))
          .toList(growable: false),
    );
  }
}

class DailyBookEntry {
  const DailyBookEntry({
    required this.code,
    required this.date,
    required this.body,
    required this.audio,
  });

  final String code;
  final String date;
  final String body;
  final String audio;

  bool get hasBody => body.trim().isNotEmpty;

  factory DailyBookEntry.fromJson(Map<String, dynamic> json) {
    return DailyBookEntry(
      code: (json['code'] as String? ?? '').trim(),
      date: (json['date'] as String? ?? '').trim(),
      body: (json['body'] as String? ?? '').trim(),
      audio: (json['audio'] as String? ?? '').trim(),
    );
  }
}

class FatherSaying {
  const FatherSaying({required this.saint, required this.text});
  final String saint;
  final String text;

  factory FatherSaying.fromJson(Map<String, dynamic> json) {
    return FatherSaying(
      saint: (json['saint'] as String? ?? '').trim(),
      text: (json['text'] as String? ?? '').trim(),
    );
  }
}

class DailyBundle {
  const DailyBundle({
    required this.synaxarium,
    required this.synaxariumByCode,
    required this.defnar,
    required this.defnarByCode,
    required this.verses,
    required this.sayings,
  });

  final List<DailyBookEntry> synaxarium;
  final Map<String, DailyBookEntry> synaxariumByCode;
  final List<DailyBookEntry> defnar;
  final Map<String, DailyBookEntry> defnarByCode;
  final List<String> verses;
  final List<FatherSaying> sayings;
}
