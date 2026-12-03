/// First name for greetings (“Assalamu alaykum, Yousef”).
///
/// Keeps Arabic compound first names whole: a leading عبد / أبو / أم (and
/// Latin Abd / Abdul / Abu / Umm) joins the next word, so
/// “عبد الرحمن السيد” → “عبد الرحمن”. Falls back to the trimmed input.
String firstName(String fullName) {
  final parts = fullName.trim().split(RegExp(r'\s+'));
  if (parts.isEmpty || parts.first.isEmpty) return fullName.trim();
  final head = parts.first;
  if (parts.length > 1 && _compoundPrefixes.contains(head.toLowerCase())) {
    return '$head ${parts[1]}';
  }
  return head;
}

const _compoundPrefixes = {
  'عبد',
  'أبو',
  'ابو',
  'أم',
  'ام',
  'abd',
  'abdul',
  'abdel',
  'abu',
  'umm',
};
