import 'dart:async';
import 'dart:developer' as dev;

import 'package:bunti_client/util/firebase/FirebaseSingleton.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_database/firebase_database.dart';

class PrizeUtil {
  final FirebaseUtil _fbUtil;
  final FirebaseDatabase _db = FirebaseDatabase.instance;
  final CloudFunctions _cFunc = CloudFunctions.instance;

  StreamController<Map<dynamic, dynamic>> _prizeController = StreamController<Map<dynamic, dynamic>>();
  Stream<Map<dynamic, dynamic>> onPrizeChange;

  HttpsCallable _createFunc;
  HttpsCallable _deleteFunc;
  HttpsCallable _updateFunc;

  Map<dynamic, dynamic> prizes = Map<dynamic, dynamic>();
  List<String> sortedPids = List<String>();

  PrizeUtil(this._fbUtil) {
    onPrizeChange = _prizeController.stream.asBroadcastStream();

    _db.reference().child('prizes')..onChildAdded.listen((e) => _addUpdateTransformer(e))..onChildChanged.listen((e) => _addUpdateTransformer(e))..onChildRemoved.listen((e) => _deleteTransformer(e));

    _createFunc = _cFunc.getHttpsCallable(functionName: 'createPrize');
    _deleteFunc = _cFunc.getHttpsCallable(functionName: 'deletePrize');
    _updateFunc = _cFunc.getHttpsCallable(functionName: 'updatePrize');
  }

  List<Map<dynamic, dynamic>> _addUpdateTransformer(Event e) {
    prizes[e.snapshot.key] = e.snapshot.value;
    prizes[e.snapshot.key]['name'] ??= 'missing_value';
    prizes[e.snapshot.key]['category'] ??= 'missing_value';
    prizes[e.snapshot.key]['pid'] ??= e.snapshot.key;
    prizes[e.snapshot.key]['index'] ??= -999;
    if (!sortedPids.contains(e.snapshot.key)) {
      sortedPids.add(e.snapshot.key);
      sortedPids.sort((p1, p2) => prizes[p1]['index'] - prizes[p2]['index']);
    }
    _prizeController.sink.add(prizes);
  }

  List<Map<dynamic, dynamic>> _deleteTransformer(Event e) {
    prizes.remove(e.snapshot.key);
    sortedPids.remove(e.snapshot.key);
    _prizeController.sink.add(prizes);
  }

  Future<void> createPrize([dynamic data]) => _createFunc.call(data);
  Future<void> deletePrize([dynamic data]) => _deleteFunc.call(data);
  Future<void> updatePrize([dynamic data]) => _updateFunc.call(data);
}
