import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:http/http.dart' as http;
import '../../../const/app_contants.dart';
import '../../../services/shared_preference.dart';
import '../../home/screens/template_screen.dart';
import 'login.dart';
import 'package:video_player/video_player.dart';
import 'update_required_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  late VideoPlayerController _controller;
  String? _remoteVersion;
  String? _currentVersion;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.asset("assets/images/splash.mp4")
      ..initialize().then((_) {
        setState(() {});
        _controller.play();
      });

    _controller.addListener(() async {
      if (_controller.value.position == _controller.value.duration) {
        await _maybeNavigateAfterVersionCheck();
      }
    });

    _fetchVersions();
  }

  Future<void> _fetchVersions() async {
    try {
      final info = await PackageInfo.fromPlatform();
      _currentVersion = info.version; // e.g., 1.0.2
    } catch (_) {}

    try {
      final resp = await http.get(Uri.parse('https://codevance.org/AUCRAC/Users/app_version/getAppVersion.php'));
      if (resp.statusCode == 200) {
        _remoteVersion = resp.body.trim();
      }
    } catch (_) {}
    if (mounted) setState(() {});
  }

  bool _isOutdated(String? current, String? required) {
    if (current == null || required == null) return false;
    List<int> parse(String v) => v.split('.').map((e) => int.tryParse(e) ?? 0).toList();
    final a = parse(current);
    final b = parse(required);
    for (int i = 0; i < (a.length > b.length ? a.length : b.length); i++) {
      final ai = i < a.length ? a[i] : 0;
      final bi = i < b.length ? b[i] : 0;
      if (ai < bi) return true;
      if (ai > bi) return false;
    }
    return false;
  }

  Future<void> _maybeNavigateAfterVersionCheck() async {
    if (_remoteVersion == null) return;
    print("shouldForce ${_currentVersion} ${_remoteVersion}");
    final shouldForce = _isOutdated(_currentVersion, _remoteVersion);
    if (shouldForce) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => UpdateRequiredScreen(currentVersion: _currentVersion ?? '-', requiredVersion: _remoteVersion ?? '-', androidPackageId: 'com.AUCRAK.userapp'),
        ),
      );
      return;
    } else {
      if (SharedPreferenceHelper.getData(key: AppConstants.userToken) != null) {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const TemplateScreen()));
      } else {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const LoginScreen()));
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    SystemUiOverlayStyle style = const SystemUiOverlayStyle(statusBarIconBrightness: Brightness.dark, statusBarColor: Colors.white);
    return Scaffold(
      backgroundColor: Colors.white,
      body: AnnotatedRegion(
        value: style,
        child: SafeArea(
          child: Center(
            child: _controller.value.isInitialized ? AspectRatio(aspectRatio: _controller.value.aspectRatio, child: VideoPlayer(_controller)) : const CircularProgressIndicator(),
          ),
        ),
      ),
    );
  }
}
