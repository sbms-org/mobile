import 'package:flutter/material.dart';

class ShimmerContainer extends StatefulWidget {
  final double width;
  final double height;
  final double borderRadius;

  const ShimmerContainer({
    super.key,
    this.width = double.infinity,
    required this.height,
    this.borderRadius = 12,
  });

  @override
  State<ShimmerContainer> createState() => _ShimmerContainerState();
}

class _ShimmerContainerState extends State<ShimmerContainer>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();
    _animation = Tween<double>(begin: -2, end: 2).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOutSine),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.borderRadius),
            gradient: LinearGradient(
              begin: Alignment(_animation.value - 1, 0),
              end: Alignment(_animation.value + 1, 0),
              colors: [
                Colors.grey.shade200,
                Colors.grey.shade50,
                Colors.grey.shade200,
              ],
            ),
          ),
        );
      },
    );
  }
}

class DashboardShimmer extends StatelessWidget {
  const DashboardShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ShimmerContainer(height: 16, width: 120),
          const SizedBox(height: 8),
          const ShimmerContainer(height: 28, width: 200),
          const SizedBox(height: 24),
          Row(
            children: const [
              Expanded(child: ShimmerContainer(height: 100)),
              SizedBox(width: 16),
              Expanded(child: ShimmerContainer(height: 100)),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: const [
              Expanded(child: ShimmerContainer(height: 100)),
              SizedBox(width: 16),
              Expanded(child: ShimmerContainer(height: 100)),
            ],
          ),
          const SizedBox(height: 32),
          const ShimmerContainer(height: 20, width: 180),
          const SizedBox(height: 16),
          const ShimmerContainer(height: 220),
          const SizedBox(height: 32),
          const ShimmerContainer(height: 20, width: 200),
          const SizedBox(height: 16),
          const ShimmerContainer(height: 60),
          const SizedBox(height: 12),
          const ShimmerContainer(height: 60),
          const SizedBox(height: 12),
          const ShimmerContainer(height: 60),
        ],
      ),
    );
  }
}
