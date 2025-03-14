// import 'package:datafarm/constants/app_settings.dart';
// import 'package:flutter/material.dart';
// import 'package:datafarm/widgets/bridge_expansion_tile.dart';
// import 'package:datafarm/services/data/data_classes.dart';
// import 'package:datafarm/services/data/df_data_provider.dart';
// import 'dart:async';

// class BridgeView extends StatefulWidget {
//   const BridgeView({super.key});

//   @override
//   State<BridgeView> createState() => _BridgeViewState();
// }

// class _BridgeViewState extends State<BridgeView> {
//   List<Bridge> bridges = [];
//   bool isLoading = true;
//   bool isError = false;
//   String errorMessage = '';
//   late String userEmail;
//   String? expandedBridgeId;

//   @override
//   void initState() {
//     // Post user to database if they do not exist already
//     _initialise();
//     fetchBridges();
//     super.initState();
//   }

//   Future<void> _initialise() async {
//     userEmail = AppSettings().getEmail();
//   }

//   Future<void> fetchBridges() async {
//     setState(() {
//       isLoading = true;
//       isError = false;
//     });

//     try {
//       List<Bridge> fetchedBridges = await DFDataProvider().getUserBridges(userEmail);
//       setState(() {
//         bridges = fetchedBridges;
//         isLoading = false;
//       });
//     } catch (e) {
//       setState(() {
//         isLoading = false;
//         isError = true;
//         errorMessage = 'Failed to fetch bridges: $e';
//       });
//     }
//   }

//   Future<void> refresh() async {
//     await fetchBridges();
//     setState(() {});
//   }

//   // Function to expand/collapse bridge
//   void setExpandedBridge(String bridgeId) {
//     setState(() {
//       if (expandedBridgeId == bridgeId) {
//         expandedBridgeId = null; // Collapse if already expanded
//       } else {
//         expandedBridgeId = bridgeId;
//       }
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('All Bridges'),
//         actions: [
//           IconButton(
//             onPressed: () {
//               showDialog(
//                 context: context,
//                 builder: (BuildContext context) {
//                   return AlertDialog(
//                     title: const Text('Info'),
//                     content: const Text('This page displays all bridges in the system.'),
//                     actions: <Widget>[
//                       TextButton(
//                         onPressed: () {
//                           Navigator.of(context).pop();
//                         },
//                         child: const Text('OK'),
//                       ),
//                     ],
//                   );
//                 },
//               );
//             },
//             icon: const Icon(Icons.info),
//           ),
//         ],
//       ),
//       body: Padding(
//         padding: const EdgeInsets.all(8.0),
//         child: isLoading
//             ? const Center(child: CircularProgressIndicator())
//             : isError
//                 ? Center(
//                     child: Column(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         const Text('Failed to fetch bridges.'),
//                         const SizedBox(height: 10),
//                         ElevatedButton(
//                           onPressed: fetchBridges,
//                           child: const Text('Retry'),
//                         ),
//                       ],
//                     ),
//                   )
//                 : ListView(
//                     children: bridges.map((bridge) {
//                       return Card(
//                         elevation: 4,
//                         margin: const EdgeInsets.symmetric(vertical: 8),
//                         child: BridgeExpansionTile(
//                           bridge: bridge,
//                           isExpanded: expandedBridgeId == bridge.bridgeId,
//                           onExpansionChanged: () => setExpandedBridge(bridge.bridgeId),
//                           refresh: refresh,
//                         ),
//                       );
//                     }).toList(),
//                   ),
//       ),
//     );
//   }
// }
