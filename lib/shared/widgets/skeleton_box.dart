import 'package:material_ui/material_ui.dart';
import 'package:field_log/app/theme/app_colors.dart';
import 'package:field_log/app/theme/app_radius.dart';

class SkeletonBox extends StatefulWidget {
  const SkeletonBox({required this.width, required this.height, super.key});

  final double width;
  final double height;

  @override
  State<SkeletonBox> createState() => _SkeletonBoxState();
}

class _SkeletonBoxState extends State<SkeletonBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: AppRadius.sm,
            color: Color.lerp(
              AppColors.divider,
              AppColors.surface,
              _controller.value,
            ),
          ),
        );
      },
    );
  }
}
