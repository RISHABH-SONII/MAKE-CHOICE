
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

class PersonalizeVideo extends StatefulWidget {
  const PersonalizeVideo({super.key});

  @override
  State<PersonalizeVideo> createState() => _PersonalizeVideoState();
}

class _PersonalizeVideoState extends State<PersonalizeVideo> {
  late YoutubePlayerController _youtubePlayerController;
  bool isPlaying = false; // Track playback state
  bool _hasError = false;

  @override
  void initState() {
    super.initState();

    // Try to get YouTube video ID
    String? videoId = YoutubePlayer.convertUrlToId("https://www.youtube.com/watch?v=0KLFCdx2rIY");

    if (videoId != null) {
      _youtubePlayerController = YoutubePlayerController(
        initialVideoId: videoId,
        flags: const YoutubePlayerFlags(
          showLiveFullscreenButton: false,
          autoPlay: false,
          mute: false,
        ),
      )..addListener(_playerListener);
    }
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
      ),
      builder: (context, player) {
        return Container(
          width: MediaQuery.of(context).size.width / 1.2,
          height: 230,
          color: Colors.black,
          child: _hasError
              ? Column(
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
                        final Uri url = Uri.parse("https://www.youtube.com/watch?v=0KLFCdx2rIY");
                        if (await canLaunchUrl(url)) {
                          await launchUrl(url, mode: LaunchMode.externalApplication);
                        }
                      },
                      icon: const Icon(Icons.open_in_new),
                      label: const Text("Watch on YouTube"),
                    ),
                  ],
                )
              : YoutubePlayer(
                  controller: _youtubePlayerController,
                  liveUIColor: Colors.amber,
                ),
        );
      },
    );
  }
}




// class VideoPlayerScreen extends StatefulWidget {
//   final String videoUrl;
//
//   VideoPlayerScreen({Key? key, required this.videoUrl}) : super(key: key);
//
//   @override
//   _VideoPlayerScreenState createState() => _VideoPlayerScreenState();
// }
//
// class _VideoPlayerScreenState extends State<VideoPlayerScreen> {
//   late YoutubePlayerController _youtubePlayerController;
//   bool isPlaying = false; // Track playback state
//
//   @override
//   void initState() {
//     super.initState();
//
//     // Try to get YouTube video ID
//     String? videoId = YoutubePlayer.convertUrlToId(widget.videoUrl);
//
//     if (videoId != null) {
//       _youtubePlayerController = YoutubePlayerController(
//         initialVideoId: videoId,
//         flags: YoutubePlayerFlags(
//           autoPlay: true,
//           mute: false,
//         ),
//       );
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return SafeArea(
//       child: Scaffold(
//         backgroundColor: Colors.black,
//         appBar: AppBar(
//           backgroundColor: Colors.transparent,
//           elevation: 0,
//           actions: [
//             Padding(
//               padding: const EdgeInsets.only(right: 18, top: 18),
//               child: IconButton(
//                 icon: Icon(Icons.cancel, color: Colors.white, size: 30),
//                 onPressed: () {
//                   Navigator.pop(context);
//                 },
//               ),
//             ),
//           ],
//         ),
//         body:    YoutubePlayer(
//           controller: _youtubePlayerController,
//           liveUIColor: Colors.amber,
//         ),
//
//         // Center(
//         //   child: Stack(
//         //     children: [
//         //       YoutubePlayer(
//         //         controller: _youtubePlayerController,
//         //         liveUIColor: Colors.amber,
//         //       ),
//         //       if (!isPlaying) // Show the play button only when the video is paused
//         //         Positioned(
//         //           bottom: 80,
//         //           left: MediaQuery.of(context).size.width / 2 - 25,
//         //           child: Container(
//         //             decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white38),
//         //             child: IconButton(
//         //               icon: Icon(
//         //                 isPlaying ? Icons.pause : Icons.play_arrow, // Play button when video is paused
//         //                 color: Colors.black,
//         //                 size: 50,
//         //               ),
//         //               onPressed: () {
//         //                 setState(() {
//         //                   if (isPlaying) {
//         //                     _youtubePlayerController.pause();
//         //                   } else {
//         //                     _youtubePlayerController.play();
//         //                   }
//         //                   isPlaying = !isPlaying;
//         //                 });
//         //               },
//         //             ),
//         //           ),
//         //         ),
//         //     ],
//         //   ),
//         // ),
//       ),
//     );
//   }
//
//   @override
//   void dispose() {
//     _youtubePlayerController.dispose();
//     super.dispose();
//   }
// }