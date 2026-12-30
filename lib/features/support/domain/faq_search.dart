import 'entities/support_entities.dart';

/// Questions of [category] (any when null) that contain [query] in the
/// question or the answer, in [languageCode].
List<FaqItem> searchFaq(
  List<FaqItem> items, {
  required String languageCode,
  String query = '',
  SupportCategory? category,
}) {
  final q = query.trim().toLowerCase();
  return [
    for (final item in items)
      if ((category == null || item.category == category) &&
          (q.isEmpty ||
              item.question.of(languageCode).toLowerCase().contains(q) ||
              item.answer.of(languageCode).toLowerCase().contains(q)))
        item,
  ];
}
