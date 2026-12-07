import 'package:material_ui/material_ui.dart';

import '../../foundation/usayd_icons.dart';
import '../../tokens/token_context.dart';
import '../../tokens/usayd_colors.dart';
import '../../tokens/usayd_spacing.dart';
import '../ornament/ornament_geometry.dart';
import '../status_chip/status_chip.dart';
import 'sticker_decoration.dart';

part 'items/path_connector.dart';
part 'items/path_node.dart';
part 'items/path_station_card.dart';

/// Station state on the kids path.
enum KidsStationState { mastered, current, upcoming }

/// One station.
class KidsStation {
  const KidsStation({
    required this.title,
    required this.subtitle,
    required this.state,
  });

  final String title;
  final String subtitle;
  final KidsStationState state;
}

/// Memorization path (`.k-path`): a painted winding road in a start-side
/// rail (green where reached, dashed ahead) with a station card beside each
/// stop. The current station's card carries [currentAction]; the road ends
/// at [finish]. Announced as an ordered list; rows grow with text scale.
class KidsPath extends StatelessWidget {
  const KidsPath({
    super.key,
    required this.stations,
    required this.semanticLabel,
    this.currentAction,
    this.finish,
  });

  final List<KidsStation> stations;
  final String semanticLabel;

  /// Shown inside the current station's card (e.g. “Continue this station”).
  final Widget? currentAction;

  /// Content of the last stop (finish treasure + badge text).
  final Widget? finish;

  /// Node centre across the rail (start-relative fraction): a gentle meander.
  static double _x(int i) => i.isEven ? 0.36 : 0.64;

  bool _reached(int i) =>
      i < stations.length && stations[i].state != KidsStationState.upcoming;

  @override
  Widget build(BuildContext context) {
    final end = finish;
    final n = stations.length;
    final total = end == null ? n : n + 1;
    final allDone =
        n > 0 && stations.every((s) => s.state == KidsStationState.mastered);
    final rows = <Widget>[
      for (var i = 0; i < n; i++)
        _PathRow(
          road: _RoadSpec(
            xTop: i == 0 ? null : (_x(i - 1) + _x(i)) / 2,
            xNode: _x(i),
            xBottom: i == total - 1 ? null : (_x(i) + _x(i + 1)) / 2,
            topDone: _reached(i),
            bottomDone: i + 1 < n ? _reached(i + 1) : allDone,
          ),
          node: _PathNode(state: stations[i].state),
          card: _StationCard(
            station: stations[i],
            action: stations[i].state == KidsStationState.current
                ? currentAction
                : null,
          ),
          semanticLabel: '${stations[i].title}, ${stations[i].subtitle}',
        ),
      if (end != null)
        _PathRow(
          road: _RoadSpec(
            xTop: n == 0 ? null : (_x(n - 1) + _x(n)) / 2,
            xNode: _x(n),
            xBottom: null,
            topDone: allDone,
            bottomDone: allDone,
          ),
          node: _FinishNode(reached: allDone),
          card: _FinishCard(child: end),
        ),
    ];
    return Semantics(
      label: semanticLabel,
      container: true,
      explicitChildNodes: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: rows,
      ),
    );
  }
}

/// One stop: road rail (node on the road) + card. The rail stretches to the
/// card's height so the road stays continuous at any text size.
class _PathRow extends StatelessWidget {
  const _PathRow({
    required this.road,
    required this.node,
    required this.card,
    this.semanticLabel,
  });

  final _RoadSpec road;
  final Widget node;
  final Widget card;

  /// Spoken summary; when null the card's own semantics are used.
  final String? semanticLabel;

  static const double railWidth = 92;

  @override
  Widget build(BuildContext context) {
    final label = semanticLabel;
    final row = IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: railWidth,
            child: CustomPaint(
              painter: _RoadPainter(
                spec: road,
                rtl: context.isRtl,
                edge: context.tokens.line,
                surface: context.tokens.bgSubtle,
                done: context.tokens.ok,
                ahead: context.tokens.lineStrong,
              ),
              child: Align(
                alignment: AlignmentDirectional(road.xNode * 2 - 1, 0),
                child: ExcludeSemantics(child: node),
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: UsaydSpace.s6),
              child: card,
            ),
          ),
        ],
      ),
    );
    if (label == null) return row;
    return Semantics(
      container: true,
      label: label,
      explicitChildNodes: true,
      child: row,
    );
  }
}
