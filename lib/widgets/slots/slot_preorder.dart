// import 'package:canteenapp/widgets/cards/card.dart';
// import 'package:canteenapp/data_models/slot_model.dart';
// import 'package:flutter/material.dart';

// class SlotPreOrder extends StatefulWidget {
//   final Slot slot;

//   const SlotPreOrder({
//     required this.slot,
//     Key? key,
//   }) : super(key: key);

//   @override
//   State<SlotPreOrder> createState() => _SlotPreOrderState();
// }

// class _SlotPreOrderState extends State<SlotPreOrder> {
//   List<PreFoodCard> _buildFoodCards() {
//     return widget.slot.orderList.map((item) {
//       return PreFoodCard(foodId: item.foodId);
//     }).toList();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       onTap: () {
//         Navigator.of(context).push(
//           PageRouteBuilder(
//             pageBuilder: (context, animation, secondaryAnimation) =>
//                 SlotPreOrderWindow(
//               foodList: _buildFoodCards(),
//               slotName: widget.slot.name,
//               slotTime: widget.slot.getSlotTiming(),
//             ),
//             transitionsBuilder:
//                 (context, animation, secondaryAnimation, child) {
//               const begin = Offset(1.0, 0.0);
//               const end = Offset.zero;
//               final tween = Tween(begin: begin, end: end);
//               final offsetAnimation = animation.drive(tween);

//               return SlideTransition(position: offsetAnimation, child: child);
//             },
//           ),
//         );
//       },
//       child: Container(
//         margin: const EdgeInsets.symmetric(vertical: 7),
//         decoration: BoxDecoration(
//           color: const Color(0xFFF9F9F9),
//           borderRadius: BorderRadius.circular(32),
//         ),
//         child: Padding(
//           padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(
//                 widget.slot.name,
//                 style: const TextStyle(
//                   fontFamily: "Satoshi",
//                   fontSize: 18,
//                   fontVariations: [
//                     FontVariation('wght', 700),
//                   ],
//                 ),
//               ),
//               Text(
//                 widget.slot.getSlotTiming(),
//                 style: const TextStyle(
//                   fontFamily: "Satoshi",
//                   fontSize: 14,
//                   fontVariations: [
//                     FontVariation('wght', 500),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }

// class SlotPreOrderWindow extends StatefulWidget {
//   final String slotName;
//   final String slotTime;
//   final List<PreFoodCard> foodList;

//   const SlotPreOrderWindow({
//     required this.foodList,
//     required this.slotName,
//     required this.slotTime,
//     Key? key,
//   }) : super(key: key);

//   @override
//   State<SlotPreOrderWindow> createState() => _SlotPreOrderWindowState();
// }

// class _SlotPreOrderWindowState extends State<SlotPreOrderWindow> {
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: CustomScrollView(
//         slivers: [
//           const SliverToBoxAdapter(child: SizedBox(height: 30)),
//           SliverAppBar(
//             backgroundColor: Colors.transparent,
//             pinned: true,
//             leading: IconButton(
//               icon: const Icon(Icons.arrow_back),
//               onPressed: () => Navigator.of(context).pop(),
//             ),
//             flexibleSpace: Container(
//               margin: const EdgeInsets.only(left: 60, right: 15, top: 7),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     widget.slotName,
//                     style: const TextStyle(
//                       fontFamily: "Satoshi",
//                       fontSize: 18,
//                       fontVariations: [
//                         FontVariation('wght', 700),
//                       ],
//                     ),
//                   ),
//                   Text(
//                     widget.slotTime,
//                     style: const TextStyle(
//                       fontFamily: "Satoshi",
//                       fontSize: 10,
//                       fontVariations: [
//                         FontVariation('wght', 500),
//                       ],
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//           SliverList(
//             delegate: SliverChildBuilderDelegate(
//               (context, index) => widget.foodList[index],
//               childCount: widget.foodList.length,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
