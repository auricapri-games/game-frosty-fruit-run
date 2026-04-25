import 'package:flutter/material.dart';

import '../core/direction.dart';
import '../ds/app_colors.dart';

/// Touch d-pad: 4 directional buttons + an ICE action in the centre.
/// Used in mobile/web layouts where keyboard isn't expected.
class DpadControls extends StatelessWidget {
  const DpadControls({
    required this.onMove,
    required this.onIce,
    super.key,
  });

  final void Function(Direction) onMove;
  final VoidCallback onIce;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 200,
      height: 200,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Align(
            alignment: Alignment.topCenter,
            child: _DpadButton(
              icon: Icons.arrow_drop_up,
              onPressed: () => onMove(Direction.up),
              key: const Key('dpad_up'),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: _DpadButton(
              icon: Icons.arrow_drop_down,
              onPressed: () => onMove(Direction.down),
              key: const Key('dpad_down'),
            ),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: _DpadButton(
              icon: Icons.arrow_left,
              onPressed: () => onMove(Direction.left),
              key: const Key('dpad_left'),
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: _DpadButton(
              icon: Icons.arrow_right,
              onPressed: () => onMove(Direction.right),
              key: const Key('dpad_right'),
            ),
          ),
          _IceButton(onPressed: onIce),
        ],
      ),
    );
  }
}

class _DpadButton extends StatelessWidget {
  const _DpadButton({required this.icon, required this.onPressed, super.key});

  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 60,
      height: 60,
      child: Material(
        color: AppColors.backgroundAlt.withOpacity(0.85),
        shape: const CircleBorder(),
        elevation: 4,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          child: Icon(icon, color: AppColors.text, size: 38),
        ),
      ),
    );
  }
}

class _IceButton extends StatelessWidget {
  const _IceButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 64,
      height: 64,
      child: Material(
        color: AppColors.primary,
        shape: const CircleBorder(),
        elevation: 6,
        child: InkWell(
          key: const Key('ice_action'),
          customBorder: const CircleBorder(),
          onTap: onPressed,
          child: const Icon(
            Icons.ac_unit,
            color: AppColors.text,
            size: 30,
          ),
        ),
      ),
    );
  }
}
