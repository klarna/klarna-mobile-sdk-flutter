import 'package:flutter/foundation.dart' show internal;
import 'package:flutter/painting.dart' show Color;

/// Horizontal alignment of a messaging placement's text and of its lines.
///
/// The values follow the layout direction of the `Directionality` around the
/// view, whatever the direction of the text itself: [start] is left in a
/// left-to-right layout and right in a right-to-left layout.
enum KlarnaMessagingTextAlignment {
  start('start'),
  center('center'),
  end('end');

  const KlarnaMessagingTextAlignment(this.wireValue);

  @internal
  final String wireValue;
}

/// Position of the Klarna badge in a credit promotion badge placement.
///
/// [start] and [end] pin the badge to an edge of the placement, following the
/// layout direction. [startOfText] places it right before the text, so it
/// moves with the text alignment.
enum KlarnaMessagingBadgeAlignment {
  start('start'),
  end('end'),
  startOfText('startOfText');

  const KlarnaMessagingBadgeAlignment(this.wireValue);

  @internal
  final String wireValue;
}

/// Visual style of a Klarna messaging placement.
///
/// A property left `null` keeps the placement's default:
/// - `creditPromotionAutoSize` text is centered and `creditPromotionBadge`
///   text is aligned to the start.
/// - The badge sits at the start of the text
///   ([KlarnaMessagingBadgeAlignment.startOfText]).
/// - The font is the SDK's text font on Android and the system font on iOS.
/// - The font size is 14 (sp on Android, pt on iOS). On iOS, a placement with
///   neither [fontAsset] nor [fontSize] set stays at a fixed 14 pt.
/// - The text color comes from the configuration's theme.
///
/// The style has no background color. The placement is transparent, so set
/// the background on a widget around the view, such as a `ColoredBox`.
final class KlarnaMessagingPlacementStyle {
  const KlarnaMessagingPlacementStyle({
    this.textAlignment,
    this.badgeAlignment,
    this.fontAsset,
    this.fontSize,
    this.textColor,
  });

  final KlarnaMessagingTextAlignment? textAlignment;

  /// Only used by `creditPromotionBadge`. `creditPromotionAutoSize` ignores it,
  /// because its Klarna logo is part of the text.
  final KlarnaMessagingBadgeAlignment? badgeAlignment;

  /// Path of a font file declared under `flutter: assets:` or `fonts:` in the
  /// app's `pubspec.yaml`, e.g. `assets/fonts/Brand-Regular.ttf`.
  ///
  /// The plugin loads the file natively, because the native view can't see
  /// Flutter fonts by family name. If the file can't be loaded, the default
  /// font is used.
  final String? fontAsset;

  /// Font size, in sp on Android and pt on iOS.
  ///
  /// On iOS, a placement with [fontAsset] or [fontSize] set follows the
  /// system text size. A size that isn't positive and finite counts as unset.
  final double? fontSize;

  /// Color of the text and its links. A fixed color doesn't follow dark mode.
  final Color? textColor;

  @override
  bool operator ==(Object other) =>
      other is KlarnaMessagingPlacementStyle &&
      other.textAlignment == textAlignment &&
      other.badgeAlignment == badgeAlignment &&
      other.fontAsset == fontAsset &&
      other.fontSize == fontSize &&
      other.textColor == textColor;

  @override
  int get hashCode => Object.hash(
        textAlignment,
        badgeAlignment,
        fontAsset,
        fontSize,
        textColor,
      );
}
