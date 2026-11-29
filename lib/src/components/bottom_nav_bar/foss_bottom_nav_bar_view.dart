part of 'foss_bottom_nav_bar.dart';

// Fixed cell geometry. The glyph is a touch dimension rather than type, so it
// does not grow with the text scaler; the label absorbs the scale and the cell
// grows past the floor with it.
const double _minCellHeight = 56;
const double _disabledOpacity = 0.64;

/// One destination cell: the glyph over its label, the badge pinned to the
/// glyph, hover cursor, focus wiring and the keyboard focus ring, and the
/// semantics that expose it as a selectable tab. Selection and keyboard state
/// are owned by [_FossBottomNavBarState] and flow in through callbacks; this
/// widget only renders and forwards intent.
class _NavCell extends StatefulWidget {
  const _NavCell({
    required this.label,
    required this.icon,
    required this.badge,
    required this.enabled,
    required this.selected,
    required this.visuals,
    required this.gap,
    required this.padY,
    required this.badgeOffset,
    required this.focusNode,
    required this.onSelect,
    required this.onKeyEvent,
  });

  final String label;
  final Widget? icon;
  final Widget? badge;
  final bool enabled;
  final bool selected;
  final _NavVisuals visuals;
  final double gap;
  final double padY;
  final double badgeOffset;
  final FocusNode focusNode;
  final VoidCallback onSelect;
  final KeyEventResult Function(KeyEvent event) onKeyEvent;

  @override
  State<_NavCell> createState() => _NavCellState();
}

class _NavCellState extends State<_NavCell> {
  // True only while focused under keyboard navigation; a tap focuses the cell
  // too, but in touch highlight mode, so it paints no ring.
  bool _showRing = false;

  @override
  Widget build(BuildContext context) {
    final visuals = widget.visuals;
    final enabled = widget.enabled;
    final color = widget.selected
        ? visuals.selectedColor
        : visuals.unselectedColor;

    final column = Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: widget.gap,
      children: <Widget>[
        if (widget.icon case final icon?)
          Stack(
            // The badge overhangs the glyph box; the default clip would eat it.
            clipBehavior: Clip.none,
            children: <Widget>[
              IconTheme.merge(
                data: IconThemeData(size: visuals.iconSize, color: color),
                child: ExcludeSemantics(child: icon),
              ),
              if (widget.badge case final badge?)
                // Anchored just inside the glyph's end edge and grown outward,
                // so a badge wider than the gap overhangs the cell rather than
                // covering the glyph it belongs to.
                PositionedDirectional(
                  top: -widget.badgeOffset,
                  start: visuals.iconSize - widget.badgeOffset,
                  child: ExcludeSemantics(child: badge),
                ),
            ],
          ),
        Text(
          widget.label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: visuals.labelStyle.copyWith(color: color),
        ),
      ],
    );

    // Keys reach this node from the cell's own node below it, so the bar's
    // navigation runs before the app-level activate shortcuts.
    Widget interactive = Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: (_, event) => widget.onKeyEvent(event),
      child: FocusableActionDetector(
        focusNode: widget.focusNode,
        enabled: enabled,
        mouseCursor: enabled
            ? SystemMouseCursors.click
            : SystemMouseCursors.basic,
        onShowFocusHighlight: (value) => setState(() => _showRing = value),
        // The floor sits on the cell rather than the bar, so the target is the
        // full bar height without an intrinsic-height pass over the row.
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: visuals.minHeight),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTap: enabled
                ? () {
                    widget.focusNode.requestFocus();
                    widget.onSelect();
                  }
                : null,
            child: CustomPaint(
              foregroundPainter: _showRing
                  ? _FocusRingPainter(
                      color: visuals.ringColor,
                      radius: visuals.ringRadius,
                    )
                  : null,
              // No Center here: the floor already tightens the cell's minimum
              // height and the column centres inside it. A Center would expand
              // to whatever maximum height the parent offers, stretching the
              // bar in any bounded-height slot.
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: widget.padY),
                child: column,
              ),
            ),
          ),
        ),
      ),
    );

    if (!enabled) {
      interactive = Opacity(
        opacity: _disabledOpacity,
        child: IgnorePointer(child: interactive),
      );
    }

    return Semantics(
      role: SemanticsRole.tab,
      container: true,
      selected: widget.selected,
      enabled: enabled,
      button: true,
      label: widget.label,
      onTap: enabled ? widget.onSelect : null,
      child: ExcludeSemantics(child: interactive),
    );
  }
}

/// Paints the keyboard focus ring: a superellipse stroke inset just inside the
/// cell edge, so the abutting cells and the bar edge never clip it.
class _FocusRingPainter extends CustomPainter {
  const _FocusRingPainter({required this.color, required this.radius});

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRSuperellipse(
      RSuperellipse.fromRectAndRadius(
        (Offset.zero & size).deflate(_ringWidth / 2),
        Radius.circular(radius - _ringWidth / 2),
      ),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = _ringWidth,
    );
  }

  @override
  bool shouldRepaint(_FocusRingPainter old) =>
      old.color != color || old.radius != radius;
}
