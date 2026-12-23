enum ChantLang {
  arabic,
  coptic;

  String get labelAr => this == ChantLang.coptic ? 'قبطي' : 'عربي';

  static ChantLang fromString(String value) {
    return value.toLowerCase() == 'coptic' ? ChantLang.coptic : ChantLang.arabic;
  }
}

class ChantItem {
  const ChantItem({
    required this.id,
    required this.title,
    required this.lang,
    required this.audio,
    required this.durationSec,
    required this.bodyAr,
    required this.bodyCoptic,
  });

  final String id;
  final String title;
  final ChantLang lang;
  final String audio; // e.g. "audio/oshy_dead_coptic.mp3"
  final int durationSec;
  final String bodyAr;
  final String bodyCoptic;

  String get assetPath => 'assets/$audio';

  factory ChantItem.fromJson(Map<String, dynamic> json) {
    return ChantItem(
      id: json['id'] as String,
      title: json['title'] as String,
      lang: ChantLang.fromString(json['lang'] as String? ?? 'arabic'),
      audio: json['audio'] as String? ?? '',
      durationSec: (json['durationSec'] as num?)?.toInt() ?? 0,
      bodyAr: json['bodyAr'] as String? ?? '',
      bodyCoptic: json['bodyCoptic'] as String? ?? '',
    );
  }
}

class RiteSection {
  const RiteSection({
    required this.id,
    required this.title,
    required this.itemIds,
  });

  final String id;
  final String title;
  final List<String> itemIds;

  factory RiteSection.fromJson(Map<String, dynamic> json) {
    return RiteSection(
      id: json['id'] as String,
      title: json['title'] as String,
      itemIds: (json['items'] as List<dynamic>).cast<String>(),
    );
  }
}

class GuideTopic {
  const GuideTopic({
    required this.id,
    required this.title,
    required this.image,
    required this.body,
  });

  final String id;
  final String title;
  final String image; // e.g. "images/tasbeha.png"
  final String body;

  String get assetPath => 'assets/$image';

  factory GuideTopic.fromJson(Map<String, dynamic> json) {
    return GuideTopic(
      id: json['id'] as String,
      title: json['title'] as String,
      image: json['image'] as String? ?? '',
      body: json['body'] as String? ?? '',
    );
  }
}

class MardatCatalog {
  MardatCatalog({
    required this.sections,
    required this.items,
    required this.topics,
    required this.availableAssets,
  }) : itemsById = {for (final item in items) item.id: item},
       sectionsById = {for (final sec in sections) sec.id: sec};

  final List<RiteSection> sections;
  final List<ChantItem> items;
  final List<GuideTopic> topics;
  final Set<String> availableAssets;
  final Map<String, ChantItem> itemsById;
  final Map<String, RiteSection> sectionsById;

  int get totalRiteItemRefs =>
      sections.fold<int>(0, (sum, sec) => sum + sec.itemIds.length);

  List<ChantItem> itemsForSection(RiteSection section) {
    return [
      for (final id in section.itemIds)
        if (itemsById[id] != null) itemsById[id]!,
    ];
  }

  int sectionDurationSec(RiteSection section) {
    return itemsForSection(section)
        .fold<int>(0, (sum, item) => sum + item.durationSec);
  }

  bool hasAudioAsset(ChantItem item) {
    return availableAssets.contains(item.assetPath);
  }

  bool hasTopicImage(GuideTopic topic) {
    return availableAssets.contains(topic.assetPath);
  }

  /// Finds the first section containing [itemId], useful for opening from search/favourites.
  RiteSection? firstSectionForItem(String itemId) {
    for (final sec in sections) {
      if (sec.itemIds.contains(itemId)) return sec;
    }
    return null;
  }
}
