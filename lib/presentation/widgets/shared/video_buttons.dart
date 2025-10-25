import 'package:flutter/material.dart';
import 'package:widgetapp_220083/config/helpers/human_formants.dart';
import 'package:video_player/video_player.dart';
import 'package:widgetapp_220083/domain/entities/video_post.dart';

class VideoButton extends StatelessWidget {
  final VideoPost? video;
  final VideoPlayerController? controller;
  final Future<void> Function()? onToggleMute;

  const VideoButton({
    Key? key,
    this.video,
    this.controller,
    this.onToggleMute,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _CustomIconButton(
          value: video?.likes ?? 0,
          iconData: Icons.favorite,
          iconColor: Colors.red,
        ),
        const SizedBox(height: 20),
        _CustomIconButton(
          value: video?.views ?? 0,
          iconData: Icons.remove_red_eye_outlined,
        ),
        const SizedBox(height: 20),
        _CustomIconButton(
          value: video?.comments ?? 0,
          iconData: Icons.mode_comment_outlined,
        ),
        const SizedBox(height: 20),

        // Mute/Unmute button that reflects controller volume
        if (controller != null) ...[
          ValueListenableBuilder<VideoPlayerValue>(
            valueListenable: controller!,
            builder: (context, value, _) {
              final isMuted = (value.volume <= 0.01);
              return _CustomIconButton(
                value: 0,
                iconData: isMuted ? Icons.volume_off : Icons.volume_up,
                onPressed: () async {
                  // First, perform an immediate, local toggle on the controller so UI updates right away.
                  try {
                    debugPrint('VideoButton: before press, controller.volume=${controller!.value.volume}');
                    final newVolume = isMuted ? 1.0 : 0.0;
                    await controller!.setVolume(newVolume);
                    debugPrint('VideoButton: after local setVolume, controller.volume=${controller!.value.volume}');

                    // Then call the parent handler if provided so it can update stored previous volume or perform other logic.
                    if (onToggleMute != null) {
                      await onToggleMute!();
                    }
                  } catch (e) {
                    debugPrint('VideoButton: error toggling volume: $e');
                  }
                },
              );
            },
          ),
        ] else ...[
          _CustomIconButton(value: 0, iconData: Icons.volume_up),
        ],
        const SizedBox(height: 20),

        // Note: play/pause button moved to center overlay in FullScreenPlayer
      ],
    );
  }
}

class _CustomIconButton extends StatelessWidget {
  final int value;
  final IconData iconData;
  final Color? iconColor;
  final VoidCallback? onPressed;
  const _CustomIconButton({
    Key? key,
    required this.value,
    required this.iconData,
    this.iconColor,
    this.onPressed,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        IconButton(
          onPressed: onPressed ?? () {},
          icon: Icon(iconData, color: iconColor ?? Colors.white, size: 30),
        ),

        if (value > 0)
          Text(
            HumanFormats.humanReadableNumber(value.toDouble()),
            style: const TextStyle(color: Colors.white),
          )
      ],
    );
  }
}