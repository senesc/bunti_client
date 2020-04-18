import 'dart:async';
import 'dart:developer' as dev;

import 'package:bunti_client/util/firebase/FirebaseSingleton.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_database/firebase_database.dart';

class SessionUtil {
  final FirebaseUtil _fbUtil;
  final FirebaseDatabase _fbDb = FirebaseDatabase.instance;
  final CloudFunctions _func = CloudFunctions.instance;

  HttpsCallable _createSession;

  Map<String, Map<dynamic, dynamic>> sessions =
      Map<String, Map<dynamic, dynamic>>();
  Map<String, Map<dynamic, dynamic>> ongoingSession =
      Map<String, Map<dynamic, dynamic>>();

  StreamController<Map<String, Map<dynamic, dynamic>>> _sessionsController =
      StreamController<Map<String, Map<dynamic, dynamic>>>();
  Stream<Map<String, Map<dynamic, dynamic>>> onSessionChange;

  StreamController<Map<String, Map<dynamic, dynamic>>> _ongoingController =
      StreamController<Map<String, Map<dynamic, dynamic>>>();
  Stream<Map<String, Map<dynamic, dynamic>>> onOngoingChange;

  SessionUtil(this._fbUtil) {
    onSessionChange = _sessionsController.stream.asBroadcastStream();
    onOngoingChange = _ongoingController.stream.asBroadcastStream();

    _createSession = _func.getHttpsCallable(functionName: 'createSession');

    _fbDb.reference().child('sessions')
      ..onChildAdded.listen((e) => _updateTransformer(e))
      ..onChildChanged.listen((e) => _updateTransformer(e));

    _fbDb.reference().child('ongoing')
      ..onChildAdded.listen((e) => _ongoingUpdateTransformer(e))
      ..onChildChanged.listen((e) => _ongoingUpdateTransformer(e))
      ..onChildRemoved.listen((e) => _ongoingResetTransformer(e));
  }

  void _updateTransformer(Event e) {
    sessions[e.snapshot.key.toString()] = e.snapshot.value;
    _sessionsController.sink.add(sessions);
  }

  void _ongoingUpdateTransformer(Event e) {
    ongoingSession[e.snapshot.key.toString()] = e.snapshot.value;
    _ongoingController.sink.add(ongoingSession);
  }

  void _ongoingResetTransformer(Event e) {
    ongoingSession = Map();
    _ongoingController.sink.add(ongoingSession);
  }

  Future<void> changeOngoingFromIndex(int uI, int pI, int value) async {
    var uid = _fbUtil.users.users.keys.elementAt(uI);
    var pid = _fbUtil.prizes.prizes.keys.elementAt(pI);
    int newVal;
    if (!ongoingSession.containsKey(uid)) {
      ongoingSession[uid] = Map();
      newVal = 0;
    }
    newVal ??= (ongoingSession[uid][pid] ?? 0);
    newVal += value;
    if (newVal >= 0) {
      await _fbDb.reference().child('ongoing/${uid}').update({pid: newVal});
    }
  }

  Future<void> setOngoingFromIndex(int uI, int pI, dynamic value,
      {bool exclusive = false}) async {
    var uid = _fbUtil.users.users.keys.elementAt(uI);
    var pid = _fbUtil.prizes.prizes.keys.elementAt(pI);
    if (!ongoingSession.containsKey(uid)) {
      ongoingSession[uid] = Map();
    }
    await _fbDb.reference().child('ongoing/${uid}').update({pid: value});
  }

  Future<void> setApproval(String sid, bool value) => _fbDb
      .reference()
      .child('sessions/$sid/approval/${_fbUtil.currentUser.uid}')
      .set(value);

  Future<void> uploadSession([dynamic session]) async =>
      _createSession.call(session);

  Future<void> resetServerSession() async =>
      _fbDb.reference().child('ongoing').remove();
}
