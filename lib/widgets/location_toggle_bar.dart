import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

class SaveLocToggleBar extends StatefulWidget {
  const SaveLocToggleBar({Key? key}) : super(key: key);

  // Make the GlobalKey public
  static final GlobalKey<SaveLocToggleBarState> toggleBarKey =
      GlobalKey<SaveLocToggleBarState>();

  @override
  State<SaveLocToggleBar> createState() => SaveLocToggleBarState();
}

class SaveLocToggleBarState extends State<SaveLocToggleBar> {
  bool saveLocationToggle = false;
  String locationCoord = "disabled";

  //get user location
  Future<Position> _getCurrentLoc() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return Future.error('Location services are disabled.');
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return Future.error('Location permissions are denied.');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return Future.error(
          'Location permissions are permanently denied, cannot process request. Disable save location and proceed.');
    }

    return await Geolocator.getCurrentPosition();
  }

  Future<String> getCoordinates() async {
    if (saveLocationToggle) {
      Position pos = await _getCurrentLoc();
      locationCoord = '${pos.latitude},${pos.longitude}';
    } else {
      locationCoord = "disabled";
    }
    return locationCoord;
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          'Save device location',
          style: TextStyle(fontSize: 16.0),
        ),
        Align(
          alignment: Alignment.centerRight,
          child: Switch(
            value: saveLocationToggle,
            activeColor: Colors.red,
            onChanged: (bool value) {
              setState(() {
                saveLocationToggle = value;
              });
            },
          ),
        ),
      ],
    );
  }
}
