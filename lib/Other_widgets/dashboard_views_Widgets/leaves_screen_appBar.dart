// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';

// enum SearchType { date, name }

// class LeavesScreenAppBar extends StatelessWidget {
//   final SearchType searchType;
//   final Function(String)? onSearch;

//   const LeavesScreenAppBar({
//     super.key,
//     required this.searchType,
//     this.onSearch,
//   });

//   void showSearchDialog(BuildContext context) {
//     final TextEditingController textController = TextEditingController();
//     final hintText =
//         searchType == SearchType.date
//             ? 'Search by Month/Date (e.g. 2025-06)'
//             : 'Search by Name';

//     showGeneralDialog(
//       context: context,
//       barrierDismissible: true,
//       barrierLabel: 'Search',
//       transitionDuration: const Duration(milliseconds: 300),
//       pageBuilder:
//           (_, __, ___) => Align(
//             alignment: Alignment.topCenter,
//             child: Material(
//               borderRadius: BorderRadius.circular(16),
//               child: Container(
//                 margin: EdgeInsets.only(top: 40.h),
//                 padding: EdgeInsets.all(16.w),
//                 width: MediaQuery.of(context).size.width * 0.95,
//                 decoration: BoxDecoration(
//                   color: Colors.white,
//                   borderRadius: BorderRadius.circular(16),
//                 ),
//                 child: Column(
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     Row(
//                       children: [
//                         IconButton(
//                           onPressed: () => Navigator.pop(context),
//                           icon: const Icon(Icons.arrow_back_ios),
//                         ),
//                         Expanded(
//                           child: TextField(
//                             controller: textController,
//                             autofocus: true,
//                             keyboardType:
//                                 searchType == SearchType.date
//                                     ? TextInputType.datetime
//                                     : TextInputType.text,
//                             decoration: InputDecoration(
//                               hintText: hintText,
//                               border: InputBorder.none,
//                             ),
//                           ),
//                         ),
//                         GestureDetector(
//                           onTap: () {
//                             final term = textController.text.trim();
//                             if (term.isNotEmpty && onSearch != null) {
//                               onSearch!(term);
//                               Navigator.pop(context);
//                             }
//                           },
//                           child: Card(
//                             color: Colors.lightGreen.shade400,
//                             shape: RoundedRectangleBorder(
//                               borderRadius: BorderRadius.circular(5),
//                             ),
//                             child: Padding(
//                               padding: EdgeInsets.symmetric(
//                                 horizontal: 15.w,
//                                 vertical: 2.h,
//                               ),
//                               child: const Icon(
//                                 Icons.send,
//                                 color: Colors.white,
//                               ),
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ),
//       transitionBuilder:
//           (_, anim, __, child) => SlideTransition(
//             position: Tween<Offset>(
//               begin: const Offset(0, -1),
//               end: Offset.zero,
//             ).animate(anim),
//             child: child,
//           ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return SafeArea(
//       child: Padding(
//         padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
//         child: Row(
//           children: [
//             Image.asset('assets/logo_image.jpg', width: 40.w, height: 40.w),
//             SizedBox(width: 10.w),
//             Expanded(
//               child: GestureDetector(
//                 onTap: () => showSearchDialog(context),
//                 child: Card(
//                   elevation: 1,
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(5.r),
//                   ),
//                   color: Colors.white,
//                   child: Container(
//                     height: MediaQuery.of(context).size.height * 0.05,
//                     padding: EdgeInsets.symmetric(horizontal: 12.w),
//                     child: Row(
//                       children: [
//                         Icon(Icons.search, size: 18.sp, color: Colors.grey),
//                         SizedBox(width: 8.w),
//                         Expanded(
//                           child: Text(
//                             searchType == SearchType.date
//                                 ? 'Search by month/date'
//                                 : 'Search by name',
//                             overflow: TextOverflow.ellipsis,
//                             style: TextStyle(
//                               color: Colors.grey,
//                               fontSize: 14.sp,
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
