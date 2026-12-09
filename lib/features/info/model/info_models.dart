/// One block of rich content, e.g. `{ "type": "paragraph", "text": "..." }`.
///
/// The CMS may send other types (heading, list, ...) so parsing is lenient:
/// unknown types with a `text` are shown as paragraphs, anything unreadable is
/// dropped.
enum ContentBlockType { heading, paragraph, list }

class ContentBlock {
  final ContentBlockType type;
  final String text;
  final List<String> items;

  const ContentBlock({
    required this.type,
    this.text = '',
    this.items = const [],
  });

  static ContentBlock? tryParse(Object? json) {
    if (json is String) {
      return json.trim().isEmpty
          ? null
          : ContentBlock(type: ContentBlockType.paragraph, text: json.trim());
    }
    if (json is! Map) return null;

    final rawType = (json['type'] as String?)?.toLowerCase() ?? 'paragraph';
    final text = ((json['text'] ?? json['content']) as Object?)
        ?.toString()
        .trim();
    final items = [
      for (final i in (json['items'] as List<dynamic>? ?? const []))
        if (i != null && i.toString().trim().isNotEmpty) i.toString().trim(),
    ];

    if (items.isNotEmpty) {
      return ContentBlock(
        type: ContentBlockType.list,
        text: text ?? '',
        items: items,
      );
    }
    if (text == null || text.isEmpty) return null;
    final isHeading =
        rawType == 'heading' || rawType == 'title' || rawType.startsWith('h');
    return ContentBlock(
      type: isHeading ? ContentBlockType.heading : ContentBlockType.paragraph,
      text: text,
    );
  }

  static List<ContentBlock> parseList(Object? json) => [
    for (final b in (json as List<dynamic>? ?? const []))
      if (tryParse(b) case final block?) block,
  ];
}

String? _str(Object? v) {
  final s = v?.toString().trim();
  return s == null || s.isEmpty ? null : s;
}

/// `GET /catalog/about-us`
class AboutUsModel {
  final String heroTitle;
  final String heroSubtitle;
  final String missionStatement;
  final List<ContentBlock> body;
  final List<String> imageUrls;
  final DateTime? updatedAt;

  const AboutUsModel({
    this.heroTitle = '',
    this.heroSubtitle = '',
    this.missionStatement = '',
    this.body = const [],
    this.imageUrls = const [],
    this.updatedAt,
  });

  bool get isEmpty =>
      heroTitle.isEmpty &&
      heroSubtitle.isEmpty &&
      missionStatement.isEmpty &&
      body.isEmpty &&
      imageUrls.isEmpty;

  factory AboutUsModel.fromJson(Map<String, dynamic> json) => AboutUsModel(
    heroTitle: _str(json['heroTitle']) ?? '',
    heroSubtitle: _str(json['heroSubtitle']) ?? '',
    missionStatement: _str(json['missionStatement']) ?? '',
    body: ContentBlock.parseList(json['body']),
    imageUrls: [
      for (final m in (json['mediaImages'] as List<dynamic>? ?? const []))
        if (_imageUrl(m) case final url?) url,
    ],
    updatedAt: DateTime.tryParse(_str(json['updatedAt']) ?? ''),
  );

  static String? _imageUrl(Object? m) =>
      m is Map ? _str(m['url'] ?? m['imageUrl'] ?? m['src']) : _str(m);
}

/// A single open position from `GET /catalog/careers`.
class JobModel {
  final String id;
  final String title;
  final String? department;
  final String? location;
  final String? employmentType;
  final String? description;
  final String? applyUrl;

  const JobModel({
    required this.id,
    required this.title,
    this.department,
    this.location,
    this.employmentType,
    this.description,
    this.applyUrl,
  });

  factory JobModel.fromJson(Map<String, dynamic> json) => JobModel(
    id: _str(json['id']) ?? _str(json['title']) ?? '',
    title: _str(json['title']) ?? '',
    department: _str(json['department']),
    location: _str(json['location']),
    employmentType: _str(json['employmentType'] ?? json['type']),
    description: _str(json['description'] ?? json['summary']),
    applyUrl: _str(json['applyUrl'] ?? json['applyLink'] ?? json['url']),
  );
}

/// `GET /catalog/careers`: `{ content: {...}, jobs: [...] }`.
class CareersModel {
  final String heroTitle;
  final String heroSubtitle;
  final List<JobModel> jobs;

  const CareersModel({
    this.heroTitle = '',
    this.heroSubtitle = '',
    this.jobs = const [],
  });

  factory CareersModel.fromJson(Map<String, dynamic> json) {
    final content = json['content'] as Map<String, dynamic>? ?? const {};
    return CareersModel(
      heroTitle: _str(content['heroTitle']) ?? '',
      heroSubtitle: _str(content['heroSubtitle']) ?? '',
      jobs: [
        for (final j in (json['jobs'] as List<dynamic>? ?? const []))
          if (j is Map<String, dynamic>) JobModel.fromJson(j),
      ],
    );
  }
}

/// A CMS text page (`/catalog/pages/privacy`, `/catalog/pages/terms`).
class LegalPageModel {
  final String title;
  final List<ContentBlock> content;
  final DateTime? updatedAt;

  const LegalPageModel({
    required this.title,
    this.content = const [],
    this.updatedAt,
  });

  factory LegalPageModel.fromJson(Map<String, dynamic> json) => LegalPageModel(
    title: _str(json['title']) ?? '',
    content: ContentBlock.parseList(json['content']),
    updatedAt: DateTime.tryParse(_str(json['updatedAt']) ?? ''),
  );
}
