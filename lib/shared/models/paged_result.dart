import '../../core/utils/json_utils.dart';

/// One page of results plus the pagination `meta` from the API.
class PagedResult<T> {
  final List<T> items;
  final int total;
  final int page;
  final int pageSize;

  const PagedResult({
    required this.items,
    required this.total,
    required this.page,
    required this.pageSize,
  });

  bool get hasMore => page * pageSize < total;

  factory PagedResult.fromBody(
    Map<String, dynamic> body,
    T Function(Map<String, dynamic>) parse,
  ) {
    final meta = body['meta'] as Map<String, dynamic>? ?? const {};
    final items = parseList(body['data'], parse);
    return PagedResult(
      items: items,
      total: (meta['total'] as num?)?.toInt() ?? items.length,
      page: (meta['page'] as num?)?.toInt() ?? 1,
      pageSize: (meta['pageSize'] as num?)?.toInt() ?? items.length,
    );
  }
}
