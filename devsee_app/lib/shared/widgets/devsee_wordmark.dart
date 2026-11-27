import 'package:flutter/material.dart';

import '../../app/theme/devsee_tokens.dart';

class DevSeeWordmark extends StatelessWidget {
  const DevSeeWordmark({super.key, this.fontSize = 32});

  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontFamily: DevSeeType.headingFamily,
      fontSize: fontSize,
      fontWeight: FontWeight.w800,
      fontVariations: const [FontVariation.weight(800)],
      letterSpacing: -fontSize * 0.035,
      height: 1.1,
      color: DevSeeColors.primaryText,
    );
    return Semantics(
      label: 'DevSee',
      excludeSemantics: true,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          textDirection: TextDirection.ltr,
          children: [
            Text('Dev', style: style),
            ShaderMask(
              blendMode: BlendMode.srcIn,
              shaderCallback: DevSeeEffects.wordmarkGradient.createShader,
              child: Text('See', style: style),
            ),
          ],
        ),
      ),
    );
  }
}
