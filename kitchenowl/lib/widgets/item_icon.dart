import 'package:flutter/material.dart';
import 'package:kitchenowl/helpers/custom_item_icon.dart';
import 'package:kitchenowl/item_icons.dart';
import 'package:kitchenowl/models/item.dart';
import 'package:kitchenowl/services/api/api_service.dart';
import 'package:kitchenowl/widgets/image_provider.dart';

Widget? buildItemIcon(Item item) {
  final bundledIcon = ItemIcons.get(item);
  if (bundledIcon != null) return Icon(bundledIcon);

  final slug = customItemIconSlug(item.icon);
  return slug == null ? null : _ServerItemIcon(slug: slug);
}

class _ServerItemIcon extends StatelessWidget {
  final String slug;

  const _ServerItemIcon({required this.slug});

  @override
  Widget build(BuildContext context) {
    final size = IconTheme.of(context).size ?? 24.0;
    final url = '${ApiService.getInstance().baseUrl}/item-icons/$slug.png';
    return Image(
      image: getImageProvider(context, url),
      width: size,
      height: size,
      fit: BoxFit.contain,
      excludeFromSemantics: true,
      errorBuilder: (context, error, stackTrace) =>
          const Icon(Icons.broken_image_outlined),
    );
  }
}
