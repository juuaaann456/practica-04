import 'package:flutter/material.dart';
import 'package:widgetapp_220083/domain/entities/video_post.dart';
import 'package:widgetapp_220083/presentation/widgets/video/fullscreen_player.dart';
import 'package:widgetapp_220083/presentation/widgets/shared/video_buttons.dart';

class VideoScrollableView extends StatelessWidget {

  final List<VideoPost> videos;
  const VideoScrollableView({super.key, required this.videos});

  @override
  Widget build(BuildContext context) {
    return PageView.builder(
      scrollDirection: Axis.vertical,
      physics: const BouncingScrollPhysics(),
      itemCount: videos.length,
      itemBuilder: (context, index) {
        final VideoPost videoPost = videos[index];
        return Stack(
          children: [
            // Video Player + gradiente
            SizedBox.expand(
              child: FullScreenPlayer(
                videoUrl: videoPost.videoUrl,
                caption: videoPost.caption,
                videoPost: videoPost,
              ),
            ),
            // Botones
            Positioned(
              bottom: 40,
              right: 20,
              child: VideoButton(video:videoPost),
            ),
          ],
        );
      },
    );
  }
}