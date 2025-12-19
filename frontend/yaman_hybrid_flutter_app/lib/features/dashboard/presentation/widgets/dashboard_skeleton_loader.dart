import 'package:flutter/material.dart';

class DashboardSkeletonLoader extends StatefulWidget {
  final int itemCount;
  final int crossAxisCount;

  const DashboardSkeletonLoader({
    this.itemCount = 6,
    this.crossAxisCount = 2,
    super.key,
  });

  @override
  State<DashboardSkeletonLoader> createState() => _DashboardSkeletonLoaderState();
}

class _DashboardSkeletonLoaderState extends State<DashboardSkeletonLoader>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: widget.crossAxisCount,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      children: List.generate(widget.itemCount, (index) {
        return _SkeletonCard(animationController: _animationController);
      }),
    );
  }
}

class _SkeletonCard extends StatelessWidget {
  final AnimationController animationController;

  const _SkeletonCard({required this.animationController});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animationController,
      builder: (context, child) {
        return Card(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _ShimmerBox(
                  animation: animationController,
                  width: 40,
                  height: 40,
                  borderRadius: 8,
                ),
                const SizedBox(height: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _ShimmerBox(
                      animation: animationController,
                      width: double.infinity,
                      height: 12,
                      borderRadius: 4,
                    ),
                    const SizedBox(height: 8),
                    _ShimmerBox(
                      animation: animationController,
                      width: 120,
                      height: 20,
                      borderRadius: 4,
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ShimmerBox extends StatelessWidget {
  final Animation<double> animation;
  final double width;
  final double height;
  final double borderRadius;

  const _ShimmerBox({
    required this.animation,
    required this.width,
    required this.height,
    required this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        gradient: LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            Colors.grey[300]!,
            Colors.grey[200]!,
            Colors.grey[300]!,
          ],
          stops: [
            animation.value - 0.3,
            animation.value,
            animation.value + 0.3,
          ],
        ),
      ),
    );
  }
}

class ListSkeletonLoader extends StatefulWidget {
  final int itemCount;

  const ListSkeletonLoader({
    this.itemCount = 5,
    super.key,
  });

  @override
  State<ListSkeletonLoader> createState() => _ListSkeletonLoaderState();
}

class _ListSkeletonLoaderState extends State<ListSkeletonLoader>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: widget.itemCount,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        return _ListSkeletonItem(animationController: _animationController);
      },
    );
  }
}

class _ListSkeletonItem extends StatelessWidget {
  final AnimationController animationController;

  const _ListSkeletonItem({required this.animationController});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animationController,
      builder: (context, child) {
        return Card(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _ShimmerBox(
                            animation: animationController,
                            width: 200,
                            height: 14,
                            borderRadius: 4,
                          ),
                          const SizedBox(height: 8),
                          _ShimmerBox(
                            animation: animationController,
                            width: 150,
                            height: 12,
                            borderRadius: 4,
                          ),
                        ],
                      ),
                    ),
                    _ShimmerBox(
                      animation: animationController,
                      width: 60,
                      height: 24,
                      borderRadius: 4,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _ShimmerBox(
                  animation: animationController,
                  width: double.infinity,
                  height: 8,
                  borderRadius: 4,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
