import 'package:mysql1/mysql1.dart';
import 'package:datafarm_client/utils/sql/sql_constants.dart';

class SQLConnection {
  // static final SQLConnection _shared = SQLConnection._sharedInstance();
  // factory SQLConnection() => _shared;
  // SQLConnection._sharedInstance();

  late final MySqlConnection sqlConn;

  Future<MySqlConnection> getConnection() async {
    final settings = ConnectionSettings(
      host: host,
      port: port,
      user: user,
      password: password,
      db: db,
    );

    try {
      return await MySqlConnection.connect(settings);
    } on Exception catch (_) {
      rethrow;
    }
  }
  
  Future<void> close() async {
    await sqlConn.close();
  }

  Future<Results> query(String query) async {
    try {
      return await sqlConn.query(query);
    } catch (e) {
      rethrow;
    }
  }
}
