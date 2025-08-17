import 'package:AUC.RAK/features/home/models/auction_in_home_model.dart';
import 'package:AUC.RAK/helper/app_endpoints.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:shimmer/shimmer.dart';
import '../const/colors.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

class DetailsSlider extends StatefulWidget {
  final List<Images> items;
  const DetailsSlider({super.key, required this.items});

  @override
  State<DetailsSlider> createState() => _DetailsSliderState();
}

class _DetailsSliderState extends State<DetailsSlider>
    with SingleTickerProviderStateMixin {
  int currentIndex = 0;
  final NumberFormat formatter = NumberFormat('#,##0', 'ar');
  final bool showGuide = true;
  late AnimationController _controller;
  late Animation<double> animation;
  PageController? controller;

  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(vsync: this, duration: const Duration(seconds: 2))
          ..repeat(reverse: true);
    animation = Tween<double>(begin: -10, end: 10)
        .animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void openFullScreenImage(int index) {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.black,
          insetPadding: EdgeInsets.zero,
          child: FullScreenSlider(
            images: widget.items,
            initialIndex: index,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return CarouselSlider(
      options: CarouselOptions(
        height: 200,
        viewportFraction: 1,
        onPageChanged: (index, reason) {
          setState(() {
            currentIndex = index;
          });
        },
        autoPlay: true,
      ),
      items: widget.items.map((i) {
        return GestureDetector(
          onTap: () =>
              openFullScreenImage(currentIndex), // Open full screen on tap
          child: Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: CachedNetworkImage(
                  width: double.infinity,
                  height: 300,
                  imageUrl: "${AppEndpoints.baseImageUrl}${i.imageURL ?? ""}",
                  fit: BoxFit.fill,
                  placeholder: (context, url) => Shimmer.fromColors(
                    baseColor: Colors.grey.shade300,
                    highlightColor: Colors.grey.shade100,
                    child: Container(
                      width: double.infinity,
                      height: 200,
                      color: Colors.grey.shade100,
                    ),
                  ),
                  errorWidget: (context, url, error) =>
                      const Icon(Icons.image_not_supported, size: 50),
                ),
              ),
              PositionedDirectional(
                bottom: 20,
                start: MediaQuery.of(context).size.width * .21,
                child: AnimatedSmoothIndicator(
                  activeIndex: currentIndex,
                  count: widget.items.length,
                  effect: const WormEffect(
                      activeDotColor: ColorManager.primaryColor,
                      dotHeight: 10,
                      dotWidth: 10),
                ),
              )

              /// Floating 360° Icon (Animated) outside fullscreen
              // Positioned(
              //   top: 10,
              //   right: 10,
              //   child: AnimatedBuilder(
              //     animation: _animation,
              //     builder: (context, child) {
              //       return Transform.translate(
              //         offset: Offset(_animation.value, 0),
              //         child: child,
              //       );
              //     },
              //     child: Container(
              //       decoration: BoxDecoration(
              //         color: Colors.black54,
              //         borderRadius: BorderRadius.circular(20),
              //       ),
              //       padding: const EdgeInsets.all(8),
              //       child: const Icon(Icons.threesixty, size: 30, color: Colors.white),
              //     ),
              //   ),
              // ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

class FullScreenSlider extends StatefulWidget {
  final List<Images> images;
  final int initialIndex;

  const FullScreenSlider({
    super.key,
    required this.images,
    required this.initialIndex,
  });

  @override
  State<FullScreenSlider> createState() => _FullScreenSliderState();
}

class _FullScreenSliderState extends State<FullScreenSlider> {
  late PageController _pageController;
  int currentIndex = 0;
  double _scale = 1.0; // Initial scale
  double _minScale = 1.0;
  double _maxScale = 4.0;
  final TransformationController _transformationController =
      TransformationController();

  void _zoomIn() {
    if (_scale < _maxScale) {
      setState(() {
        _scale += 0.5;
        _applyScale(_scale);
      });
    }
  }

  void _zoomOut() {
    if (_scale > _minScale) {
      setState(() {
        _scale -= 0.5;
        _applyScale(_scale);
      });
    }
  }

  void _applyScale(double scale) {
    // Get current matrix
    //final Matrix4 matrix = _transformationController.value;

    // Get the image center point
    final Size screenSize = MediaQuery.of(context).size;
    final Offset center = Offset(screenSize.width / 2, screenSize.height / 2);

    // Calculate new transformation matrix to keep zoom centered
    _transformationController.value = Matrix4.identity()
      ..translate(center.dx * (1 - scale), center.dy * (1 - scale))
      ..scale(scale);
  }

  @override
  void dispose() {
    _transformationController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: currentIndex);
  }

  @override
  Widget build(BuildContext context) {
    SystemUiOverlayStyle style = const SystemUiOverlayStyle(
        statusBarBrightness: Brightness.dark, statusBarColor: Colors.black);
    return Scaffold(
      appBar: AppBar(
        systemOverlayStyle: style,
        toolbarHeight: 0,
      ),
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          PageView.builder(
            controller: _pageController,
            itemCount: widget.images.length,
            onPageChanged: (index) {
              _scale = 0.5;
              _zoomIn();
              setState(() {
                currentIndex = index;
              });
            },
            itemBuilder: (context, index) {
              return ClipRect(
                child: InteractiveViewer(
                  transformationController: _transformationController,
                  panEnabled: true, // Enable panning
                  scaleEnabled: true,
                  boundaryMargin:
                      const EdgeInsets.all(80), // Add margin for panning space
                  minScale: _minScale,
                  maxScale: _maxScale,
                  child: Center(
                    // Wrap in Center to allow free movement
                    child: CachedNetworkImage(
                      imageUrl:
                          "${AppEndpoints.baseImageUrl}${widget.images[index].imageURL ?? ""}",
                      fit: BoxFit.contain, // Use contain for better scaling
                      placeholder: (context, url) => Shimmer.fromColors(
                        baseColor: Colors.grey.shade300,
                        highlightColor: Colors.grey.shade100,
                        child: Container(
                          width: double.infinity,
                          height: double.infinity,
                          color: Colors.grey.shade100,
                        ),
                      ),
                      errorWidget: (context, url, error) =>
                          const Icon(Icons.image_not_supported, size: 50),
                    ),
                  ),
                ),
              );
            },
          ),
          Positioned(
            top: 40,
            right: 20,
            child: IconButton(
              icon: const Icon(Icons.close, color: Colors.white, size: 30),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          Positioned(
            bottom: 20,
            left: 20,
            child: IconButton(
              icon: const Icon(Icons.zoom_out, color: Colors.white, size: 30),
              onPressed: _zoomOut,
            ),
          ),
          // Zoom In Button (Bottom Right)
          Positioned(
            bottom: 20,
            right: 20,
            child: IconButton(
              icon: const Icon(Icons.zoom_in, color: Colors.white, size: 30),
              onPressed: _zoomIn,
            ),
          ),
        ],
      ),
    );
  }
}
