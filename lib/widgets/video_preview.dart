import 'package:chewie/chewie.dart';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

class VideoPreview extends StatefulWidget {
  const VideoPreview({required this.videoURL, super.key});

  final String videoURL;

  @override
  State<VideoPreview> createState() => _VideoPreviewState();
}

class _VideoPreviewState extends State<VideoPreview> {
  VideoPlayerController? videoPlayerController;
  ChewieController? chewieController;

  Future<void> initializePlayer() async {
    videoPlayerController = VideoPlayerController.networkUrl(Uri.parse(widget.videoURL));

    await videoPlayerController!.initialize();
    createChewieController();
    setState(() {});
  }

  void createChewieController() {
    chewieController = ChewieController(
      videoPlayerController: videoPlayerController!,
      autoPlay: true,
      looping: true,
      allowedScreenSleep: false,
      additionalOptions: (context) {
        return <OptionItem>[
          OptionItem(onTap: (context) => toggleVideo, iconData: Icons.live_tv_sharp, title: 'تبديل شاشة الفيديو'),
        ];
      },
      hideControlsTimer: const Duration(seconds: 1),
    );
  }

  int currPlayIndex = 0;

  Future<void> toggleVideo() async {
    await videoPlayerController!.pause();
    currPlayIndex = currPlayIndex == 0 ? 1 : 0;
    await initializePlayer();
  }

  @override
  void initState() {
    super.initState();
    initializePlayer();
  }

  @override
  void dispose() {
    videoPlayerController!.dispose();
    chewieController!.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Column(
        children: [
          const SizedBox(height: 40),
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              IconButton(icon: const Icon(Icons.arrow_back_ios), onPressed: () => Navigator.pop(context)),
              const SizedBox(width: 90),
              // Text(
              //   'auction_details'.tr(),
              //   style: GoogleFonts.alexandria(textStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              // ),
            ],
          ),
          const SizedBox(height: 20),
          Expanded(
            child: Center(
              child: chewieController != null && chewieController!.videoPlayerController.value.isInitialized
                  ? Chewie(controller: chewieController!)
                  : const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [CircularProgressIndicator(), SizedBox(height: 20), Text('جاري التحميل')],
                    ),
            ),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }
}
