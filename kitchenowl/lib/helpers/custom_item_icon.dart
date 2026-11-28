const customItemIconPrefix = 'custom:';
final _iconSlug = RegExp(r'^[a-z0-9][a-z0-9_-]{0,120}$');

bool isItemIconSlug(String value) => _iconSlug.hasMatch(value);

String? customItemIconSlug(String? key) {
  if (key == null || !key.startsWith(customItemIconPrefix)) return null;
  final slug = key.substring(customItemIconPrefix.length);
  return isItemIconSlug(slug) ? slug : null;
}
