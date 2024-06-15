import 'package:datafarm/services/data/data_classes.dart';
import 'package:location/location.dart';

class MyLocationProvider {
  static final MyLocationProvider _shared = MyLocationProvider._internal();
  factory MyLocationProvider() => _shared;
  MyLocationProvider._internal();

  Location location = Location();

  Future<void> getLocation(LocationCoords locationCoords) async {
    bool serviceEnabled;
    PermissionStatus permissionGranted;
    LocationData locationData;

    serviceEnabled = await location.serviceEnabled();
    if (!serviceEnabled) {
      serviceEnabled = await location.requestService();
      if (!serviceEnabled) {
        return;
      }
    }

    permissionGranted = await location.hasPermission();
    if (permissionGranted == PermissionStatus.denied) {
      permissionGranted = await location.requestPermission();
      if (permissionGranted != PermissionStatus.granted) {
        return;
      }
    }

    locationData = await location.getLocation();

    // update coords
    locationCoords.latitude = locationData.latitude!;
    locationCoords.longitude = locationData.longitude!;
  }
}
