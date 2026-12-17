import 'package:flutter/material.dart';

/// The supplied Qadam Food shield emblem, shown on a clean white tile so it
/// stays recognizable on both light and dark surfaces.
class BrandLogo extends StatelessWidget {
  final double size;
  final bool tile;

  const BrandLogo({super.key, this.size = 40, this.tile = true});

  @override
  Widget build(BuildContext context) {
    final image = Image.asset(
      'assets/brand/qadam_food_emblem.png',
      width: size * .78,
      height: size * .88,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.high,
      semanticLabel: 'Qadam Food логотипі',
    );

    if (!tile) return SizedBox(width: size, height: size, child: image);

    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * .08),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(size * .26),
        border: Border.all(color: const Color(0xFFE6ECE7), width: .8),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0A5443).withValues(alpha: .08),
            blurRadius: size * .18,
            offset: Offset(0, size * .06),
          ),
        ],
      ),
      child: Center(child: image),
    );
  }
}
