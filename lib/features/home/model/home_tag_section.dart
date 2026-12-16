import '../../../core/utils/json_utils.dart';
import '../../deals/model/deal_model.dart';

/// One home-screen section of the `home-tag-sections` API: deals grouped by a
/// tag such as `NEW`, `HOT_DEAL`, `DEAL` or `EXPIRE_SOON`.
class HomeTagSection {
  /// Machine name (`HOT_DEAL`).
  final String tag;

  /// Section heading to show (`Hot Deal`).
  final String title;
  final List<DealModel> deals;

  const HomeTagSection({
    required this.tag,
    required this.title,
    this.deals = const [],
  });

  factory HomeTagSection.fromJson(Map<String, dynamic> json) => HomeTagSection(
    tag: json['tag'] as String? ?? '',
    title: json['title'] as String? ?? '',
    deals: parseList(json['deals'], DealModel.fromJson),
  );
}
