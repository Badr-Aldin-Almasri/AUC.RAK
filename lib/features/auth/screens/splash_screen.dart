import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../const/app_contants.dart';
import '../../../services/shared_preference.dart';
import '../../home/screens/template_screen.dart';
import 'login.dart';
import 'package:video_player/video_player.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  late VideoPlayerController _controller;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.asset("assets/images/splash.mp4")
      ..initialize().then((_) {
        setState(() {});
        _controller.play();
      });

    _controller.addListener(() {
      if (_controller.value.position == _controller.value.duration) {
        if (SharedPreferenceHelper.getData(key: AppConstants.userToken) !=
            null) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const TemplateScreen(),
            ),
          );
        } else {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const LoginScreen(),
            ),
          );
        }
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    SystemUiOverlayStyle style = const SystemUiOverlayStyle(
        statusBarIconBrightness: Brightness.dark, statusBarColor: Colors.white);
    return Scaffold(
      backgroundColor: Colors.white,
      body: AnnotatedRegion(
        value: style,
        child: SafeArea(
            child: Center(
          child: _controller.value.isInitialized
              ? AspectRatio(
                  aspectRatio: _controller.value.aspectRatio,
                  child: VideoPlayer(_controller),
                )
              : const CircularProgressIndicator(),
        )),
      ),
    );
  }
}
