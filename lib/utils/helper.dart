bool isRequestSuccessful(int statusCode) {
  final successfulStatusCodes = [200, 201];
  return successfulStatusCodes.contains(statusCode);
}
