String processUserDevice(String userDevice) {
  userDevice = userDevice.substring(1, userDevice.length - 1);
  print(userDevice);
  var output = userDevice.split(', ');
  return output[0];
}
