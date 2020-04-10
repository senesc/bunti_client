import 'dart:async';
import 'dart:core';
import 'dart:developer' as dev;

import 'package:bunti_client/util/firebase/FirebaseSingleton.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:sqflite/sqflite.dart';

class SqlSingleton {
  static final SqlSingleton _instance = SqlSingleton();
  static get instance => _instance;

  final FirebaseUtil _fbUtil = FirebaseUtil.getInstance();

  Database _db;
  FirebaseDatabase _fbDb = FirebaseDatabase.instance;
  Future<bool> initComplete;

  Map<String, Map<String, dynamic>> session =
      Map<String, Map<String, dynamic>>();
  SqlSingleton() {
    //initComplete = initDb();
    _fbUtil.users.onUserAdd.listen((newU) {
      newU.forEach((uid, u) {
        session[uid] ??= Map();
      });
    });
  }

  Future<bool> initDb() async {
    _db = await openDatabase('bunti.db',
        version: 1, onCreate: _onCreate, onOpen: _onOpen);
    return true;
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
    if (newVal >= 0) {
      session[uid][pid] = newVal;
      await _fbDb.reference().child('ongoing/${uid}').update({pid: newVal});
    }
    dev.log("$uid/$pid/${newVal.toString()}");
  }

  Future<void> uploadSession() async {
    _fbUtil.uploadSession(session);
    resetSession();
  }

  void resetSession() {
    //session = Map<String, Map<String, dynamic>>();
    session = Map.fromIterables(
        _fbUtil.users.users.keys.cast<String>(),
        List.filled(_fbUtil.users.users.length, Map<String, dynamic>(),
            growable: false));
    _fbDb.reference().child('ongoing').remove();
  }
}
