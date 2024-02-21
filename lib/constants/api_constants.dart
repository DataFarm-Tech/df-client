import 'package:datafarm/constants/appSettings.dart';
import 'package:datafarm/main.dart';
import 'package:provider/provider.dart';
import 'package:path/path.dart';

// DEFAULTS
// const host = 'https://c3d5-61-69-155-145.ngrok-free.app';
// var host = 'http://10.0.2.2:8000';

//get host from app settings
// var host = appSettings.host;

const apiKey =
    '8151D74D23320A035F6DC0717F54B978BE3A29100AE52E716170D8A84B939BAC5C14EE537D1174919F67BA916E29D4DB696E73B4296E5F6FD2BE16984B1D31F1';

// GET
const getUserNodesEndPoint = 'node/get/userEmail';
const getPHEndPoint = 'node/get/ph';
const getMoistureEndPoint = 'node/get/moisture';
const getPaddocksEndPoint = 'user/get/paddock';
const exportNodeDataEndPoint = 'node/data/export';

// POST
const postNewNodeEndPoint = 'node/add';
const postNewPaddockEndPoint = 'paddock/add';
const postNewUserEndPoint = 'user/add';

// DELETE
const deleteNodeEndPoint = 'node/delete';

//connection timeout duration
const timeoutTimeSeconds = Duration(seconds: 5);
