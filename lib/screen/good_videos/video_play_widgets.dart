import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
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
  bool _hasError = false;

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
    )..addListener(_playerListener);
  }

  void _playerListener() {
    if (_youtubePlayerController.value.hasError) {
      debugPrint("YoutubePlayer Error: ${_youtubePlayerController.value.errorCode}");
      if (mounted && !_hasError) {
        setState(() {
          _hasError = true;
        });
      }
    }
  }

  @override
  void dispose() {
    _youtubePlayerController.removeListener(_playerListener);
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
              // The player widget or fallback UI
              _hasError
                  ? Container(
                      width: double.infinity,
                      height: 230,
                      color: Colors.black,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.error_outline,
                            color: Colors.redAccent,
                            size: 42,
                          ),
                          const SizedBox(height: 10),
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 16.0),
                            child: Text(
                              "Video playback restricted in embedded player.",
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Colors.white, fontSize: 13),
                            ),
                          ),
                          const SizedBox(height: 15),
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                            ),
                            onPressed: () async {
                              final Uri url = Uri.parse(widget.videoUrl);
                              if (await canLaunchUrl(url)) {
                                await launchUrl(url, mode: LaunchMode.externalApplication);
                              }
                            },
                            icon: const Icon(Icons.open_in_new),
                            label: const Text("Watch on YouTube"),
                          ),
                        ],
                      ),
                    )
                  : player,

              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }
}
