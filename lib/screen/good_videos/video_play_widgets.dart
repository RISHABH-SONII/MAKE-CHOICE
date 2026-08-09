import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import 'package:make_choice/common%20widgets/commonAppbar.dart';
import 'package:make_choice/utils/appColors.dart';

class VideoPlayWidgets extends StatefulWidget {
  final String videoUrl;
  final String? title;
  final String? description;

  const VideoPlayWidgets({
    super.key,
    required this.videoUrl,
    this.title,
    this.description,
  });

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
        autoPlay: true,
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
    } else {
      if (mounted) {
        setState(() {}); // Refresh metadata when loaded
      }
    }
  }

  @override
  void dispose() {
    _youtubePlayerController.removeListener(_playerListener);
    _youtubePlayerController.dispose();
    super.dispose();
  }

  Future<void> _openInYouTube() async {
    final Uri url = Uri.parse(widget.videoUrl);
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    String displayTitle = widget.title ?? _youtubePlayerController.metadata.title;
    if (displayTitle.isEmpty) {
      displayTitle = "The Power of Making the Right Choices";
    }

    String channelAuthor = _youtubePlayerController.metadata.author;
    if (channelAuthor.isEmpty) {
      channelAuthor = "Make Choice Guidance";
    }

    return YoutubePlayerBuilder(
      player: YoutubePlayer(
        controller: _youtubePlayerController,
        showVideoProgressIndicator: true,
        progressIndicatorColor: AppColors.PrimaryColor,
        progressColors: const ProgressBarColors(
          playedColor: AppColors.PrimaryColor,
          handleColor: AppColors.PrimaryColor,
        ),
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
              displayTitle,
              style: GoogleFonts.nunito(
                color: Colors.white,
                fontSize: 15.0,
                fontWeight: FontWeight.w700,
              ),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ),
        ],
      ),
      builder: (context, player) {
        return Scaffold(
          backgroundColor: const Color(0xFFF8F9FA),
          appBar: CommonAppBar(
            toolbarHeight: 60,
          ),
          body: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Video Player Container
                Container(
                  width: double.infinity,
                  color: Colors.black,
                  child: _hasError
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
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                                child: Text(
                                  "Video playback restricted in embedded player.",
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.nunito(
                                    color: Colors.white,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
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
                                onPressed: _openInYouTube,
                                icon: const Icon(Icons.open_in_new),
                                label: const Text("Watch on YouTube"),
                              ),
                            ],
                          ),
                        )
                      : player,
                ),

                // Video Details Section below Player
                Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Video Title
                      Text(
                        displayTitle,
                        style: GoogleFonts.nunito(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFF2D3748),
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: 10),

                      // Channel / Creator Info Row
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColors.PrimaryColor.withOpacity(0.1),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.play_circle_fill_rounded,
                              color: AppColors.PrimaryColor,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  channelAuthor,
                                  style: GoogleFonts.nunito(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF4A5568),
                                  ),
                                ),
                                Text(
                                  "Official Video",
                                  style: GoogleFonts.nunito(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFFA0AEC0),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          OutlinedButton.icon(
                            onPressed: _openInYouTube,
                            icon: const Icon(Icons.open_in_new_rounded, size: 16, color: Colors.red),
                            label: Text(
                              "YouTube",
                              style: GoogleFonts.nunito(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: Colors.red,
                              ),
                            ),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: Colors.red),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // Description Card
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.03),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.lightbulb_outline_rounded,
                                  color: AppColors.PrimaryColor,
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  "About This Insight",
                                  style: GoogleFonts.nunito(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    color: const Color(0xFF2D3748),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              widget.description ??
                                  "Discover how your choices shape your future. Learn practical perspectives on decision-making, clarity of reason, and emotional well-being.",
                              style: GoogleFonts.nunito(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF4A5568),
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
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
