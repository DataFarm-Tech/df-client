// DEFAULTS
// const host = 'https://1aff-202-168-43-164.ngrok-free.app';
// const host = 'http://10.0.2.2:8000';
const host = 'http://172.17.0.1:8000';
const defaultUserId = 'lucasaponso@outlook.com';
const defaultNodeId = '7D852411';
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
