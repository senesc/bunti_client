import 'package:bunti_client/util/firebase/FirebaseSingleton.dart';
import 'package:sqflite/sqflite.dart';

class SqlSingleton {
  static final SqlSingleton _instance = SqlSingleton();
  static get instance => _instance;

  final FirebaseUtil _fbUtil = FirebaseUtil.getInstance();

  Database _db;
  Future<bool> initComplete;

  Map<dynamic, dynamic> session = Map<dynamic, dynamic>();
  SqlSingleton() {
    initComplete = initDb();
    _fbUtil.users.onUserAdd.listen((newU) {
      newU.forEach((uid, u) {
        session[uid] ??= Map();
      });
    });
  }

  Future<bool> initDb() async {
    _db = await openDatabase('bunti.db',
        version: 1, onCreate: _onCreate, onOpen: _onOpen);
  }

  Future<void> _onCreate(Database db, int ver) async {
    return db.execute(
        "CREATE TABLE session ( id INTEGER PRIMARY KEY AUTOINCREMENT, uid TEXT, pid TEXT, value INTEGER )");
  }

  Future<void> _onOpen(Database db) async {
    List<Map<String, dynamic>> data = await db.query('session');
    data.forEach((entry) {
      session.putIfAbsent(entry['uid'], () => Map())[entry['pid']] =
          entry['value'];
    });
  }

  Future<void> changeValueFromIndex(int uI, int pI, int value) async {
    var uid = _fbUtil.users.users.keys.elementAt(uI);
    var pid = _fbUtil.prizes.prizes.keys.elementAt(pI);
    bool newEntry = false;
    int newVal = session[uid][pid];
    if (newVal == null) {
      newEntry = true;
      newVal = 0;
    }
    newVal += value;
    if (newEntry) {
      if (newVal >= 0) {
        session[uid][pid] = newVal;
        await _db.insert('session', {'uid': uid, 'pid': pid, 'value': newVal});
      }
    } else {
      if (newVal >= 0) {
        session[uid][pid] = newVal;
        await _db.update('session', {'value': newVal},
            where: 'uid = ? AND pid = ?', whereArgs: [uid, pid]);
      }
    }
  }
}
