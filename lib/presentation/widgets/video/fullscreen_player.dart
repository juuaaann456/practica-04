import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:widgetapp_220083/presentation/widgets/video/video_background.dart';
import 'package:widgetapp_220083/presentation/widgets/shared/video_buttons.dart';

class FullScreenPlayer extends StatefulWidget {
  
  final String videoUrl;
  final String caption;
  final dynamic videoPost;
  
  const FullScreenPlayer({
    super.key,
    required this.videoUrl,
    required this.caption,
    this.videoPost,
    
    });

  @override
  State<FullScreenPlayer> createState() => _FullScreenPlayerState();
}

class _FullScreenPlayerState extends State<FullScreenPlayer>{
    late VideoPlayerController controller;
    late Future<void> _initializeVideoFuture;
  double _previousVolume = 1.0;

    @override
    void initState() {
      super.initState();

      controller = VideoPlayerController.asset(widget.videoUrl)
        ..setVolume(1.0)
        ..setLooping(true);

      _initializeVideoFuture = controller.initialize().then((_) {
        if (mounted) controller.play();
      }).catchError((error) {
        debugPrint('Video initialization error for ${widget.videoUrl}: $error');
        throw error;
      });
    }

    @override
    void dispose() {
      controller.dispose();
      super.dispose();
    }

    @override
    Widget build(BuildContext context) {
      return FutureBuilder<void>(
        future: _initializeVideoFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator(strokeWidth: 2));
          }

          if (snapshot.hasError) {
            return Align(
              alignment: Alignment.center,
              child: Container(
                padding: const EdgeInsets.all(12),
                color: Colors.black54,
                child: Text(
                  'No se pudo cargar el video: ${widget.videoUrl}',
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            );
          }

          final aspect = controller.value.aspectRatio;
          return GestureDetector(
            onTap: (){
              if(controller.value.isPlaying){
                controller.pause();
              } else {
                controller.play();
              }
            },
            child: AspectRatio(
              aspectRatio: aspect <= 0 ? MediaQuery.of(context).size.aspectRatio : aspect,
              child: Stack(
                children: [
                  VideoPlayer(controller),
                  // Gradiente
                  VideoBackground(
                    stops: const [0.8, 1.0],
                  ),
                  // Large centered play button: visible only when paused
                  Positioned.fill(
                    child: Center(
                      child: ValueListenableBuilder<VideoPlayerValue>(
                        valueListenable: controller,
                        builder: (context, value, _) {
                          final isPlaying = value.isPlaying;
                          // Show big play button only when paused/stopped
                          if (isPlaying) return const SizedBox.shrink();

                          return GestureDetector(
                            onTap: () {
                              if (controller.value.isPlaying) {
                                controller.pause();
                              } else {
                                controller.play();
                              }
                            },
                            child: Container(
                              width: 110,
                              height: 110,
                              decoration: BoxDecoration(
                                color: Colors.black45,
                                shape: BoxShape.circle,
                              ),
                              child: const Center(
                                child: Icon(
                                  Icons.play_arrow,
                                  color: Colors.white,
                                  size: 56,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  // Caption
                  Positioned(
                    bottom: 50,
                    left: 20,
                    child: _VideoCaption(caption: widget.caption),
                  ),
                  // Buttons (pass controller so they can control playback)
                  Positioned(
                    bottom: 40,
                    right: 20,
                    child: VideoButton(
                      video: widget.videoPost,
                      controller: controller,
                      onToggleMute: () async {
                        try {
                          final current = controller.value.volume;
                          if (current <= 0.01) {
                            // unmute to previous volume, ensure it's within [0.0, 1.0]
                            final unmuteVolume = _previousVolume.clamp(0.0, 1.0);
                            // If previous volume was effectively 0, fall back to 1.0
                            final toSet = (unmuteVolume <= 0.01) ? 1.0 : unmuteVolume;
                            debugPrint('Unmuting: current=$current, previous=$_previousVolume, setting=$toSet');
                            await controller.setVolume(toSet);
                            debugPrint('After unmute: controller.volume=${controller.value.volume}');
                          } else {
                            // store and mute; store a non-zero previous volume
                            _previousVolume = (current <= 0.01) ? 1.0 : current;
                            debugPrint('Muting: current=$current, storing previous=$_previousVolume');
                            await controller.setVolume(0.0);
                            debugPrint('After mute: controller.volume=${controller.value.volume}');
                          }
                          // ensure UI updates after async change
                          if (mounted) setState(() {});
                        } catch (e) {
                          debugPrint('Error toggling mute: $e');
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    }
  }
    class _VideoCaption extends StatelessWidget {
    
    final String caption;

      const _VideoCaption({Key? key, required this.caption}) : super(key: key);

      @override
        Widget build(BuildContext context) {
          final size = MediaQuery.of(context).size;
          final textStyle = Theme.of(context).textTheme.titleLarge;

          return SizedBox(
            width: size.width * 0.6,
            child: Text(caption, maxLines: 2, style: textStyle?.copyWith(color: Colors.white)),
          );
        }
      }