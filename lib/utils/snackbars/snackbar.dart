import 'package:flutter/material.dart';

SnackBar mySnackBar(String content, {int seconds = 3}) {
  return SnackBar(
    content: Text(content),
    duration: Duration(seconds: seconds),
  );
}
