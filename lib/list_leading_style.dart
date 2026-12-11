import 'package:flutter/widgets.dart';
import 'package:prism_ui/glyph_badge.dart';
import 'package:prism_ui/icons/icons.dart';

/// How rows draw a glyph that leads them. Without a [toneOf] a glyph stays a
/// line icon. With it, [apply] turns a plain [GlyphIcon] leading into a
/// [GlyphBadge] in the tone [toneOf] gives its glyph. Plain means it sets no
/// color, fill or size of its own: a glyph with any of them, such as an error
/// icon in the error color, stays as the caller drew it.
class ListLeadingStyle extends InheritedWidget {
  const ListLeadingStyle({super.key, this.toneOf, required super.child});

  final GlyphTone Function(Glyph glyph)? toneOf;

  static ListLeadingStyle? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ListLeadingStyle>();

  Widget? apply(Widget? leading) {
    final toneOf = this.toneOf;
    return switch (leading) {
      GlyphIcon(:final glyph, color: null, fill: null, size: null)
          when toneOf != null =>
        GlyphBadge(glyph: glyph, tone: toneOf(glyph)),
      _ => leading,
    };
  }

  @override
  bool updateShouldNotify(ListLeadingStyle oldWidget) =>
      toneOf != oldWidget.toneOf;
}
