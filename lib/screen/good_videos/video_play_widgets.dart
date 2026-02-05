import 'package:flutter/material.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

class VideoPlayWidgets extends StatefulWidget {
  final String videoUrl;
  const VideoPlayWidgets({super.key, required this.videoUrl});

  @override
  State<VideoPlayWidgets> createState() => _VideoPlayWidgetsState();
}

class _VideoPlayWidgetsState extends State<VideoPlayWidgets> {
  late YoutubePlayerController _youtubePlayerController;

  @override
  void initState() {
    super.initState();

    String? videoId = YoutubePlayer.convertUrlToId(widget.videoUrl);

    _youtubePlayerController = YoutubePlayerController(
      initialVideoId: videoId ?? "",
      flags: const YoutubePlayerFlags(
        autoPlay: false,
        mute: false,
        hideControls: false,
        controlsVisibleAtStart: true,
        enableCaption: true,
      ),
    );
  }

  @override
  void dispose() {
    _youtubePlayerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return YoutubePlayerBuilder(
      player: YoutubePlayer(
        controller: _youtubePlayerController,
      ),
      builder: (context, player) {
        return Scaffold(
          appBar: AppBar(title: const Text("Video")),
          body: Column(
            children: [
              // The player widget
              player,

              const SizedBox(height: 20),

            ],
          ),
        );
      },
    );
  }
}
