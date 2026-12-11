import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import 'orange_palette.dart';

/// The two fixed elliptical gradients on the prototype's page background.
class OrangePageBackground extends StatelessWidget {
  const OrangePageBackground({required this.child, super.key});
  final Widget child;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _PageBackgroundPainter(OrangePalette.of(context)),
    child: child,
  );
}

class _PageBackgroundPainter extends CustomPainter {
  const _PageBackgroundPainter(this.palette);
  final OrangePalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    canvas.drawRect(bounds, Paint()..color = palette.paper);
    if (palette.brightness == Brightness.dark) {
      final gradient = RadialGradient(
        center: const Alignment(1, -1),
        radius: 1.4,
        colors: [
          Color.lerp(palette.paper, palette.accent, .06)!,
          palette.paper,
        ],
      );
      canvas.drawRect(bounds, Paint()..shader = gradient.createShader(bounds));
      return;
    }

    void glow(Color color, Offset center, double rx, double ry) {
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.scale(rx, ry);
      canvas.drawRect(
        Rect.fromLTWH(
          -center.dx / rx,
          -center.dy / ry,
          size.width / rx,
          size.height / ry,
        ),
        Paint()
          ..shader = ui.Gradient.radial(Offset.zero, 1, [
            color,
            color.withValues(alpha: 0),
          ]),
      );
      canvas.restore();
    }

    glow(
      OrangePalette.pageOrangeGlow,
      Offset(-.10 * size.width, .30 * size.height),
      700 * .67,
      560 * .67,
    );
    glow(
      OrangePalette.pageVioletGlow,
      Offset(.85 * size.width, -.12 * size.height),
      900 * .70,
      540 * .70,
    );
  }

  @override
  bool shouldRepaint(_PageBackgroundPainter oldDelegate) =>
      palette != oldDelegate.palette;
}

class OrangeLogo extends StatelessWidget {
  const OrangeLogo({this.size = 36, super.key});
  final double size;
  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: OrangePalette.logoGradient,
        borderRadius: BorderRadius.circular(11),
      ),
      padding: EdgeInsets.all(size * .30),
      child: CustomPaint(painter: _OrangePainter()),
    ),
  );
}

class _OrangePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero), radius = size.shortestSide / 2;
    final paint = Paint()
      ..color = OrangePalette.onBrand
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, radius, paint);
    for (var i = 0; i < 4; i++) {
      final d =
          Offset(math.cos(i * math.pi / 4), math.sin(i * math.pi / 4)) * radius;
      canvas.drawLine(center - d, center + d, paint);
    }
  }

  @override
  bool shouldRepaint(_OrangePainter oldDelegate) => false;
}

class PaperCard extends StatelessWidget {
  const PaperCard({
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.header,
    this.stripe,
    this.borderColor,
    this.translucent = false,
    super.key,
  });
  final Widget child;
  final Widget? header;
  final EdgeInsetsGeometry padding;
  final Color? stripe;
  final Color? borderColor;
  final bool translucent;
  @override
  Widget build(BuildContext context) {
    final p = OrangePalette.of(context);
    final borderWidth = borderColor == null ? 1.0 : 2.0;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: translucent ? p.cardSurface : p.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor ?? p.line, width: borderWidth),
        boxShadow: p.cardShadows,
      ),
      child: Padding(
        padding: EdgeInsets.all(borderWidth),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Material(
            type: MaterialType.transparency,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (stripe != null)
                  SizedBox(height: 3, child: ColoredBox(color: stripe!)),
                ?header,
                Padding(padding: padding, child: child),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class StatusPill extends StatelessWidget {
  const StatusPill({
    required this.label,
    required this.color,
    required this.background,
    this.gradient,
    super.key,
  });
  final String label;
  final Color color, background;
  final Gradient? gradient;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
    decoration: BoxDecoration(
      color: gradient == null ? background : null,
      gradient: gradient,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      label,
      style: TextStyle(
        color: color,
        fontSize: 11,
        fontWeight: FontWeight.w700,
        height: 1.15,
      ),
    ),
  );
}

class ColorTile extends StatelessWidget {
  const ColorTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.footer,
    required this.color,
    required this.onTap,
    this.empty = false,
    this.quiet = false,
    this.badge,
    this.surface,
    this.borderColor,
    this.leadingStripe,
    this.iconSurface,
    super.key,
  });
  final String title, subtitle;
  final Widget icon, footer;
  final Color color;
  final VoidCallback onTap;
  final bool empty, quiet;
  final Widget? badge;
  final Color? surface, borderColor, leadingStripe, iconSurface;
  @override
  Widget build(BuildContext context) {
    final p = OrangePalette.of(context);
    return Semantics(
      button: true,
      child: Material(
        color: surface ?? p.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: borderColor ?? p.line),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Ink(
            decoration: leadingStripe == null
                ? null
                : BoxDecoration(
                    border: Border(
                      left: BorderSide(color: leadingStripe!, width: 3),
                    ),
                  ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: EdgeInsets.fromLTRB(
                    quiet ? 10 : 12,
                    quiet ? 10 : 12,
                    quiet ? 10 : 12,
                    quiet ? 4 : 12,
                  ),
                  decoration: BoxDecoration(
                    color: empty && !quiet ? p.emptyHeader(color) : null,
                    gradient: quiet || empty ? null : p.headerGradient(color),
                  ),
                  child: Row(
                    children: [
                      ExcludeSemantics(
                        child: Container(
                          width: quiet ? 30 : 25,
                          height: quiet ? 30 : 25,
                          padding: quiet
                              ? const EdgeInsets.all(6)
                              : EdgeInsets.zero,
                          decoration: quiet
                              ? BoxDecoration(
                                  color: iconSurface ?? p.accentSoft,
                                  borderRadius: BorderRadius.circular(8),
                                )
                              : null,
                          child: icon,
                        ),
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Text(
                          title,
                          style: TextStyle(
                            color: quiet ? p.ink : OrangePalette.onBrand,
                            fontWeight: FontWeight.w800,
                            fontSize: quiet
                                ? 12
                                : MediaQuery.sizeOf(context).width <= 760
                                ? 13.5
                                : 15,
                            height: 1.25,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (quiet || MediaQuery.sizeOf(context).width > 760)
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      quiet ? 10 : 14,
                      quiet ? 5 : 8,
                      quiet ? 10 : 14,
                      0,
                    ),
                    child: Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 12.5,
                        height: 1.5,
                        color: p.secondary,
                      ),
                    ),
                  ),
                if (badge != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(10, 8, 10, 0),
                    child: badge!,
                  ),
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    10,
                    quiet ? 5 : 8,
                    10,
                    quiet ? 10 : 14,
                  ),
                  child: footer,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class AdaptiveTiles extends StatelessWidget {
  const AdaptiveTiles({required this.children, super.key});
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
      final columns = scale > 1.4 && c.maxWidth < 600
          ? 1
          : c.maxWidth >= 1036
          ? 4
          : c.maxWidth >= 774
          ? 3
          : c.maxWidth >= 300
          ? 2
          : 1;
      return Column(
        children: [
          for (var row = 0; row < children.length; row += columns)
            Padding(
              padding: EdgeInsets.only(
                bottom: row + columns < children.length ? 12 : 0,
              ),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var column = 0; column < columns; column++) ...[
                      if (column > 0) const SizedBox(width: 10),
                      Expanded(
                        child: row + column < children.length
                            ? children[row + column]
                            : const SizedBox(),
                      ),
                    ],
                  ],
                ),
              ),
            ),
        ],
      );
    },
  );
}

/// A disclosure row whose children retain state while collapsed or resized.
class QuietFold extends StatefulWidget {
  const QuietFold({
    required this.title,
    required this.children,
    this.initiallyExpanded = false,
    this.compact = false,
    this.filledHeader = false,
    this.onExpansionChanged,
    super.key,
  });
  final Widget title;
  final List<Widget> children;
  final bool initiallyExpanded, compact, filledHeader;
  final ValueChanged<bool>? onExpansionChanged;
  @override
  State<QuietFold> createState() => _QuietFoldState();
}

class _QuietFoldState extends State<QuietFold> {
  late bool _open = widget.initiallyExpanded;
  @override
  Widget build(BuildContext context) {
    final p = OrangePalette.of(context);
    final header = Semantics(
      expanded: _open,
      button: true,
      child: InkWell(
        onTap: () {
          setState(() => _open = !_open);
          widget.onExpansionChanged?.call(_open);
        },
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: widget.compact ? 28 : 44),
          child: Padding(
            padding: EdgeInsets.symmetric(
              vertical: 7,
              horizontal: widget.filledHeader ? 8 : 0,
            ),
            child: Row(
              children: [
                if (widget.compact)
                  Icon(
                    _open ? Icons.arrow_drop_down : Icons.arrow_right,
                    size: 13,
                    color: p.accent,
                  ),
                Expanded(
                  child: DefaultTextStyle.merge(
                    style: TextStyle(
                      fontSize: widget.compact ? 12 : 13,
                      fontWeight: FontWeight.w700,
                      color: widget.compact ? p.accent : p.ink,
                    ),
                    child: widget.title,
                  ),
                ),
                if (!widget.compact)
                  Icon(
                    _open ? Icons.expand_less : Icons.expand_more,
                    size: 17,
                    color: p.accent,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.filledHeader)
          Material(
            color: p.accentSoft,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(9),
              side: BorderSide(color: p.line),
            ),
            clipBehavior: Clip.antiAlias,
            child: header,
          )
        else ...[
          if (!widget.compact) Divider(color: p.line, height: 1),
          header,
        ],
        Offstage(
          offstage: !_open,
          child: TickerMode(
            enabled: _open,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 13),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: widget.children,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class OptionChip extends StatelessWidget {
  const OptionChip({
    required this.label,
    required this.selected,
    required this.onSelected,
    this.softSelection = false,
    super.key,
  });
  final bool softSelection;
  final Widget label;
  final bool selected;
  final ValueChanged<bool> onSelected;
  @override
  Widget build(BuildContext context) {
    final p = OrangePalette.of(context);
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? (softSelection ? p.accentSoft : p.accent) : p.card,
        shape: StadiumBorder(
          side: BorderSide(color: selected ? p.accent : p.line),
        ),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: () => onSelected(!selected),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: 11,
              vertical: softSelection ? 9 : 6,
            ),
            child: DefaultTextStyle.merge(
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: selected
                    ? (softSelection ? p.accent : p.onAccent)
                    : p.secondary,
              ),
              child: label,
            ),
          ),
        ),
      ),
    );
  }
}
