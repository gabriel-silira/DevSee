import 'package:flutter/material.dart';

import '../../app/theme/devsee_tokens.dart';

enum OnboardingScene {
  discover(DevSeeColors.primary),
  share(DevSeeColors.accent),
  build(DevSeeColors.secondary);

  const OnboardingScene(this.accent);

  final Color accent;
}

class OnboardingArt extends StatelessWidget {
  const OnboardingArt({super.key, required this.scene});

  final OnboardingScene scene;

  @override
  Widget build(BuildContext context) {
    final icons = switch (scene) {
      OnboardingScene.discover => const [
        (116.0, 105.0, Icons.memory_rounded),
        (224.0, 150.0, Icons.terminal_rounded),
      ],
      OnboardingScene.share => const [
        (96.0, 69.0, Icons.code_rounded),
        (96.0, 120.0, Icons.commit_rounded),
        (96.0, 171.0, Icons.check_rounded),
      ],
      OnboardingScene.build => const [
        (180.0, 122.0, Icons.hub_outlined),
        (86.0, 66.0, Icons.person_outline_rounded),
        (276.0, 66.0, Icons.person_outline_rounded),
        (180.0, 198.0, Icons.person_outline_rounded),
      ],
    };

    return ExcludeSemantics(
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: SizedBox(
            width: 430,
            height: 275,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  colors: [
                    scene.accent.withValues(alpha: .16),
                    DevSeeColors.surface,
                  ],
                  radius: .8,
                ),
                borderRadius: DevSeeShape.panel,
                border: Border.all(color: DevSeeColors.divider),
              ),
              child: Center(
                child: SizedBox(
                  width: 360,
                  height: 240,
                  child: CustomPaint(
                    painter: _ScenePainter(scene),
                    child: Stack(
                      children: [
                        for (final (x, y, icon) in icons)
                          Positioned(
                            left: x - 14,
                            top: y - 14,
                            child: Icon(icon, size: 28, color: scene.accent),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ScenePainter extends CustomPainter {
  const _ScenePainter(this.scene);

  final OnboardingScene scene;

  @override
  void paint(Canvas canvas, Size size) {
    switch (scene) {
      case OnboardingScene.discover:
        _panel(canvas, const Rect.fromLTWH(51, 40, 130, 132));
        _panel(canvas, const Rect.fromLTWH(158, 83, 132, 134));
        _line(canvas, const Offset(174, 106), 26);
        _line(canvas, const Offset(174, 194), 54);
        _line(canvas, const Offset(68, 63), 24);
      case OnboardingScene.share:
        canvas.drawLine(
          const Offset(96, 49),
          const Offset(96, 194),
          Paint()
            ..color = scene.accent.withValues(alpha: .5)
            ..strokeWidth = 2,
        );
        for (final y in [69.0, 120.0, 171.0]) {
          _circle(canvas, Offset(96, y), 20);
          _panel(canvas, Rect.fromLTWH(132, y - 18, 140, 36));
          _line(canvas, Offset(149, y - 4), 90);
          _line(canvas, Offset(149, y + 5), 55);
        }
      case OnboardingScene.build:
        const hub = Offset(180, 122);
        for (final member in [
          const Offset(86, 66),
          const Offset(276, 66),
          const Offset(180, 198),
        ]) {
          canvas.drawLine(
            hub,
            member,
            Paint()
              ..color = scene.accent.withValues(alpha: .6)
              ..strokeWidth = 2,
          );
          _circle(canvas, member, 26);
        }
        _circle(canvas, hub, 38);
    }
  }

  void _panel(Canvas canvas, Rect bounds) {
    final panel = RRect.fromRectAndRadius(bounds, DevSeeShape.panelRadius);
    canvas.drawRRect(panel, Paint()..color = DevSeeColors.background);
    canvas.drawRRect(
      panel.deflate(.5),
      Paint()
        ..style = PaintingStyle.stroke
        ..color = scene.accent.withValues(alpha: .48),
    );
  }

  void _circle(Canvas canvas, Offset center, double radius) {
    canvas.drawCircle(center, radius, Paint()..color = DevSeeColors.background);
    canvas.drawCircle(
      center,
      radius - .5,
      Paint()
        ..style = PaintingStyle.stroke
        ..color = scene.accent.withValues(alpha: .55),
    );
  }

  void _line(Canvas canvas, Offset start, double length) {
    canvas.drawLine(
      start,
      start.translate(length, 0),
      Paint()
        ..color = scene.accent.withValues(alpha: .52)
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 3,
    );
  }

  @override
  bool shouldRepaint(_ScenePainter oldDelegate) => oldDelegate.scene != scene;
}
