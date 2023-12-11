// const host = 'http://172.105.185.127';
const host = 'http://10.0.2.2';
const port = 8000;

//api calls for get
const getUserNodesEndPoint = 'get-user-nodes';
const getPHEndPoint = 'get-ph';
const getMoistureEndPoint = 'get-moisture';
const getPaddocksEndPoint = 'get-user-paddocks';

//api calls for post
const postNewNodeEndPoint = 'add-node';
const postNewPaddockEndPoint = 'add-paddock';

const defaultUserId = 'lucasaponso@outlook.com';
const defaultNodeId = '7D852411';

const apiKey =
    '8151D74D23320A035F6DC0717F54B978BE3A29100AE52E716170D8A84B939BAC5C14EE537D1174919F67BA916E29D4DB696E73B4296E5F6FD2BE16984B1D31F1';

//connection timeout duration
const timeoutTimeSeconds = Duration(seconds: 5);
