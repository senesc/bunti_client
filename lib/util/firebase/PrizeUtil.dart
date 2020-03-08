import 'dart:async';
import 'dart:developer' as dev;

import 'package:bunti_client/util/firebase/FirebaseSingleton.dart';
import 'package:firebase_database/firebase_database.dart';

class PrizeUtil {
  final FirebaseUtil _fbUtil;
  final FirebaseDatabase _db = FirebaseDatabase.instance;
  Future<bool> initComplete;

  List<Map<dynamic, dynamic>> prizes;

  PrizeUtil(this._fbUtil) {
    initComplete = Future(() async {
      await _fbUtil.initComplete;
      prizes = await _getPrizes();
      _fbUtil.onAuthStateChanged.listen((_) async {
        prizes = await _getPrizes();
        //TODO do i need to add stream & streambuilder to refresh?
      });
      return prizes != null ? true : false;
    });
  }

  Future<List<Map<dynamic, dynamic>>> _getPrizes() async {
    try {
      Map<dynamic, dynamic> data = Map<dynamic, dynamic>.from(
          (await _db.reference().child('prizes').once()).value);
      data.forEach((k, v) {
        v['id'] = k;
        v['name'] ??= 'default';
        v['value'] ??= -1;
      });
      return List<Map<dynamic, dynamic>>.from(data.values.toList());
    } catch (e) {
      dev.log(e.toString());
      return null;
    }
  }
}
