import 'package:datafarm_client/sql/sql_constants.dart';
import 'package:datafarm_client/views/device.dart';
import 'package:mysql1/mysql1.dart';

class SqlService {
  late final MySqlConnection sqlConn;
  late final String userId;

  Stream<Iterable<Device>> getUserData() {
    // TODO
    return const Stream<Iterable<Device>>.empty();
  }

  Future<void> connect({required String userId}) async {
    // set the user id
    this.userId = userId;

    final settings = ConnectionSettings(
      host: host,
      port: port,
      user: user,
      password: password,
      db: db,
    );

    try {
      sqlConn = await MySqlConnection.connect(settings);
    } on Exception catch (_) {}
  }

  Future<void> close() async {
    await sqlConn.close();
  }

  Future<Results> query(String query) async {
    try {
      return await sqlConn.query(query);
    } catch (_) {
      rethrow;
    }
  }
}
