import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_radius.dart';
import '../../../../data/models/workout_detail.dart';
import '../../../../shared/widgets/app_network_image.dart';
import 'youtube_video_player.dart';

/// Media teratas halaman Detail Gerakan.
///
/// Video hanya dirender inline pada platform yang didukung player. Di web,
/// atau ketika video tidak tersedia, poster ditampilkan tanpa tombol play
/// palsu. Jika tidak ada video maupun gambar, section disembunyikan.
class MovementMediaSection extends StatelessWidget {
  const MovementMediaSection({
    required this.workout,
    this.playerBuilder,
    super.key,
  });

  final WorkoutDetail workout;

  /// Seam untuk widget test agar platform view tidak perlu dibangun.
  final Widget Function(String videoId)? playerBuilder;

  @override
  Widget build(BuildContext context) {
    final videoId = workout.videoId;

    if (videoId != null && !kIsWeb) {
      final builder = playerBuilder ?? (id) => YoutubeVideoPlayer(videoId: id);
      return ClipRRect(
        borderRadius: AppRadius.smallRadius,
        child: AspectRatio(
          aspectRatio: 16 / 9,
          child: builder(videoId),
        ),
      );
    }

    final imageUrl = workout.imageUrl;
    if (imageUrl == null) {
      return const SizedBox.shrink();
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        return AppNetworkImage(
          url: imageUrl,
          width: width,
          height: width * 9 / 16,
          borderRadius: AppRadius.smallRadius,
          semanticLabel: workout.title,
        );
      },
    );
  }
}
