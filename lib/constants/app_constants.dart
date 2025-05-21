//GET BY POSTING (to send payloads)
const getNodeData = 'node/get/data';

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
const getControllerDashboardEndPoint = 'user/get/controller/dashboard';
const updatePaddockEndPoint = 'paddock/edit';

// NODE
const updateNodeNameEndPoint = 'user/edit/node';

// NOTIFICATION
const getUserNotificationsEndPoint = 'notifications/get';

// Date format
const dateTimeFormat = 'yyyy-MM-dd HH:mm:ss';
const dateFormat = 'yyyy-MM-dd';

class AuthStatus {
  static String createUserSuccess = 'create-user-success';
  static String createUserFailure = 'create-user-failure';
  static String loginUserSuccess = 'login-user-success';
  static String loginUserFailure = 'login-user-failure';
}
