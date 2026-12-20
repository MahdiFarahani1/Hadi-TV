import 'package:flutter/material.dart';
import 'package:haditv/core/widgets/skeleton.dart';

class LiveTvSkeleton extends StatelessWidget {
  const LiveTvSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const AspectRatio(
          aspectRatio: 16 / 9,
          child: Skeleton(width: double.infinity, height: double.infinity),
        ),
        const SizedBox(height: 12),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: Skeleton(width: 120, height: 12, borderRadius: 6),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 72,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: 3,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (_, _) =>
                const Skeleton(width: 148, height: 72, borderRadius: 16),
          ),
        ),
      ],
    );
  }
}
