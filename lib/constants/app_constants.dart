// DEFAULTS
// const host = 'https://c3d5-61-69-155-145.ngrok-free.app';
// var host = 'http://10.0.2.2:8000';

//get host from app settings
// var host = AppSettings().host;

const apiKey =
    '8151D74D23320A035F6DC0717F54B978BE3A29100AE52E716170D8A84B939BAC5C14EE537D1174919F67BA916E29D4DB696E73B4296E5F6FD2BE16984B1D31F1';

// GET
const getUserNodesEndPoint = 'node/get/userEmail';

const getPHEndPoint = 'node/get/ph';
const getMoistureEndPoint = 'node/get/moisture';
const exportNodeDataEndPoint = 'node/data/export';
//GET BY POSTING (to send payloads)
const getDataByTime = 'node/get/data';

// POST
const postNewNodeEndPoint = 'user/add/node';
const postNewUserControllerEndPoint = 'user/add/controller';
const postNewUserEndPoint = 'user/create';

//PATCH

// DELETE
const deleteNodeEndPoint = 'user/delete/node';
const deletePaddockEndPoint = 'paddock/delete';

//connection timeout duration limit
const timeoutSeconds = Duration(seconds: 10);

// BRIDGE
const bridgeIdFile = 'bridgeId.txt';
const defaultBridgeId = 'bsn123';
const updateBridgeEndPoint = 'bridge/edit';
const deleteBridgeEndPoint = 'bridge/delete';

// SNACKBAR
const defaultSnackBarDuration = 3;

// USER
const getUserControllersEndPoint = 'user/get/controllers';
const getUserDisplayNameEndPoint = 'user/get/names';
const deleteUserEndPoint = 'user/delete/user';
const updateUserFullNameEndPoint = 'user/edit/details';
const createUserEndPoint = 'user/create';
const loginUserEndPoint = 'user/login';

// PADDOCK
const getControllerNodesEndPoint = 'user/get/node'; // needs to be changes
const updatePaddockEndPoint = 'paddock/edit';

// NODE
const updateNodeNameEndPoint = 'user/edit/node';

// Date format
const dateTimeFormat = 'yyyy-MM-dd HH:mm:ss';

class AuthStatus {
  static String createUserSuccess = 'create-user-success';
  static String createUserFailure = 'create-user-failure';
  static String loginUserSuccess = 'login-user-success';
  static String loginUserFailure = 'login-user-failure';
}
