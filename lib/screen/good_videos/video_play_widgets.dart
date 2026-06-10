import 'package:flutter/material.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import 'package:make_choice/common%20widgets/commonAppbar.dart';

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
        showVideoProgressIndicator: true,
        topActions: [
          const SizedBox(width: 8.0),
          ValueListenableBuilder<YoutubePlayerValue>(
            valueListenable: _youtubePlayerController,
            builder: (context, value, child) {
              return value.isFullScreen
                  ? IconButton(
                      icon: const Icon(
                        Icons.arrow_back,
                        color: Colors.white,
                        size: 25.0,
                      ),
                      onPressed: () {
                        _youtubePlayerController.toggleFullScreenMode();
                      },
                    )
                  : const SizedBox.shrink();
            },
          ),
          const SizedBox(width: 8.0),
          Expanded(
            child: Text(
              _youtubePlayerController.metadata.title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16.0,
              ),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ),
        ],
      ),
      builder: (context, player) {
        return Scaffold(
          appBar: CommonAppBar(
            toolbarHeight: 60,
          ),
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
