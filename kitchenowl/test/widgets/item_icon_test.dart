import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kitchenowl/helpers/custom_item_icon.dart';
import 'package:kitchenowl/item_icons.dart';
import 'package:kitchenowl/models/item.dart';
import 'package:kitchenowl/services/api/api_service.dart';
import 'package:kitchenowl/widgets/item_icon.dart';
import 'package:flutter/material.dart';

void main() {
  test('bundled keys keep the same glyph, unknown keys have no icon', () {
    final icon = buildItemIcon(Item(name: 'Apple', icon: 'apple')) as Icon;
    expect(icon.icon, ItemIcons.apple);
    expect(buildItemIcon(Item(name: 'Apple', icon: 'unknown')), isNull);
    expect(buildItemIcon(Item(name: 'Apple')), isNull);
  });

  test('custom keys accept safe file slugs and reject arbitrary URLs', () {
    expect(customItemIconSlug('custom:coffee-beans_2'), 'coffee-beans_2');
    for (final key in [
      'custom:',
      'custom:../image',
      'custom:coffee.png',
      'custom:https://example.org/coffee.png',
      'custom:a?uri=1',
      'custom:${'a' * 122}',
    ]) {
      expect(buildItemIcon(Item(name: 'Coffee', icon: key)), isNull);
    }
  });

  testWidgets('custom keys use the server image and inherited icon size',
      (tester) async {
    const path = '/item-icons/coffee.png';
    final provider = CachedNetworkImageProvider(
      '${ApiService.getInstance().baseUrl}$path',
    );
    // Keep the image pending in memory, independent of network and disk cache.
    PaintingBinding.instance.imageCache.putIfAbsent(
      provider,
      () => OneFrameImageStreamCompleter(Completer<ImageInfo>().future),
    );
    addTearDown(() => PaintingBinding.instance.imageCache.evict(provider));

    await tester.pumpWidget(IconTheme(
      data: const IconThemeData(size: 42),
      child: buildItemIcon(Item(name: 'Coffee', icon: 'custom:coffee'))!,
    ));

    final image = tester.widget<Image>(find.byType(Image));
    expect(image.image, provider);
    expect(image.width, 42);
    expect(image.height, 42);
    expect(image.errorBuilder, isNotNull);
  });
}
