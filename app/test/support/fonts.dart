/// The letters dokki is really set in, for tests that measure words: the
/// test font is far wider.
library;

import 'package:dokki/core_ui/tokens.dart';
import 'package:flutter/services.dart';

Future<void> loadDokkiFonts() async {
  final outfit = FontLoader(DokkiFont.family);
  for (final weight in ['Regular', 'Medium', 'SemiBold']) {
    outfit.addFont(rootBundle.load('assets/fonts/Outfit-$weight.ttf'));
  }
  await outfit.load();
}
