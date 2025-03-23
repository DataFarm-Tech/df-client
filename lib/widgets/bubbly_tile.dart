import 'package:flutter/material.dart';

class BubblyTile extends StatelessWidget {
  final String title;
  final double value;

  const BubblyTile({super.key, required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        // color: Colors.greenAccent[100], // Adjust color as needed
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(20.0), // Rounded corners
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).shadowColor,
            spreadRadius: 2,
            blurRadius: 7,
            offset: const Offset(0, 3), // changes position of shadow
          ),
        ],
        // gradient: LinearGradient(
        //   // Subtle gradient for shine
        //   begin: Alignment.topLeft,
        //   end: Alignment.bottomRight,
        //   colors: [
        //     Colors.greenAccent[200]!,
        //     Colors.greenAccent[100]!,
        //   ],
        // ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 18.0,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8.0),
          Text(
            '$value',
            style: const TextStyle(
              fontSize: 24.0,
              fontWeight: FontWeight.w600,
              // color: Colors.greenAccent[800],
            ),
          ),
        ],
      ),
    );
  }
}

Widget bubblyTileCluster(List<(String, double)> tilesData) {
  // List<BubblyTile> bubblyTiles = List.empty(growable: true);
  // for (var tileData in tilesData) {
  //   bubblyTiles.add(BubblyTile(title: tileData.$1, value: tileData.$2));
  // }
  print(tilesData.length);

  return GridView.count(
    crossAxisCount: tilesData.length, // Adjust number of columns
    padding: const EdgeInsets.all(8.0),
    crossAxisSpacing: 16.0,
    mainAxisSpacing: 16.0,
    shrinkWrap: true,
    // physics: const NeverScrollableScrollPhysics(), // Disable GridView scrolling
    children: tilesData.map((tileData) {
      return BubblyTile(title: tileData.$1, value: tileData.$2);
    }).toList(),
  );
}
