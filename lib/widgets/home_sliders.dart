// import 'package:cached_network_image/cached_network_image.dart';
// import 'package:carousel_slider/carousel_slider.dart';
// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';
// import 'package:shimmer/shimmer.dart';
// import '../models/sliders_model.dart';
// import '../screens/product_details_screen.dart';
//
// class HomeSlider extends StatefulWidget {
//   final List<SlidersData> items;
//   const HomeSlider({super.key, required this.items});
//
//   @override
//   State<HomeSlider> createState() => _HomeSliderState();
// }
//
// class _HomeSliderState extends State<HomeSlider> {
//   int currentIndex = 0;
//   final NumberFormat formatter = NumberFormat('#,##0', 'ar');
//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       children: [
//         CarouselSlider(
//           options: CarouselOptions(
//               height: 320,
//               viewportFraction: 1,
//               onPageChanged: (index, reason) {
//                 currentIndex = index;
//                 setState(() {});
//               },
//               autoPlay: true),
//           items: widget.items.map((i) {
//             return InkWell(
//               onTap: () {
//                 Navigator.push(
//                   context,
//                   MaterialPageRoute(
//                     builder: (context) => ProductDetailsScreen(productId: i.mAZADID ?? ""),
//                   ),
//                 );
//               },
//               child: Card(
//                 shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
//                 color: Colors.white,
//                 child: Padding(
//                   padding: const EdgeInsets.all(16),
//                   child: Column(
//                     children: [
//                       Container(
//                         decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
//                         margin: const EdgeInsets.symmetric(horizontal: 20),
//                         padding: const EdgeInsets.symmetric(vertical: 10),
//                         child: const Center(
//                           child: Text("اسرع قبل انتهاء المزاد"),
//                         ),
//                       ),
//                       const SizedBox(
//                         height: 20,
//                       ),
//                       Row(
//                         crossAxisAlignment: CrossAxisAlignment.center,
//                         children: [
//                           Container(
//                               width: 100,
//                               height: 200,
//                               margin: const EdgeInsetsDirectional.symmetric(horizontal: 16),
//                               decoration: BoxDecoration(color: Colors.transparent, borderRadius: BorderRadius.circular(10)),
//                               child: ClipRRect(
//                                 borderRadius: BorderRadius.circular(10),
//                                 child: CachedNetworkImage(
//                                   imageUrl: i.sliderImage ?? "",
//                                   fit: BoxFit.cover,
//                                   placeholder: (context, url) => Shimmer.fromColors(
//                                       baseColor: Colors.grey.shade300,
//                                       highlightColor: Colors.grey.shade100,
//                                       child: Container(
//                                         width: double.infinity,
//                                         height: 150,
//                                         color: Colors.grey.shade100,
//                                       )),
//                                 ),
//                               )),
//                           Expanded(
//                             child: Column(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 Text(
//                                   i.mazad?[0].mazadName ?? "",
//                                   style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//                                 ),
//                                 const SizedBox(
//                                   height: 10,
//                                 ),
//                                 Text(
//                                   "${formatter.format(num.parse(i.mazad?[0].mazadPrice ?? "0"))} درهم",
//                                   style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//                                 ),
//                                 const SizedBox(
//                                   height: 10,
//                                 ),
//                                 Text(
//                                   i.mazad?[0].mazadSubName ?? "",
//                                   style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//                                 ),
//                                 const SizedBox(
//                                   height: 10,
//                                 ),
//                                 Text(
//                                   i.mazad?[0].location ?? "",
//                                   style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//                                 ),
//                                 const SizedBox(
//                                   height: 10,
//                                 ),
//                                 Text(
//                                   i.mazad?[0].endTime ?? "",
//                                   style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//                                 ),
//                                 const SizedBox(
//                                   height: 10,
//                                 ),
//                                 Text(
//                                   i.mazad?[0].landArea ?? "",
//                                   style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//                                 ),
//                               ],
//                             ),
//                           )
//                         ],
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             );
//           }).toList(),
//         ),
//         const SizedBox(
//           height: 10,
//         ),
//         // Row(
//         //   mainAxisAlignment: MainAxisAlignment.center,
//         //   children: List.generate(
//         //       items.length ?? 0,
//         //       (index) => Container(
//         //             height: 12,
//         //             width: 12,
//         //             margin: const EdgeInsets.only(right: 10),
//         //             decoration: BoxDecoration(shape: BoxShape.circle, color: currentIndex == index ? Colors.red : Colors.red.withOpacity(0.3)),
//         //           )),
//         // ),
//       ],
//     );
//   }
// }
