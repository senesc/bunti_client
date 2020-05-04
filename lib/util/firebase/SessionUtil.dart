import 'dart:async';
import 'dart:developer' as dev;

import 'FirebaseSingleton.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_database/firebase_database.dart';

class SessionUtil {
  final FirebaseUtil _fbUtil;
  final FirebaseDatabase _fbDb = FirebaseDatabase.instance;
  final CloudFunctions _func = CloudFunctions.instance;

  HttpsCallable _createSession;

  Map<String, Map<dynamic, dynamic>> sessions = Map<String, Map<dynamic, dynamic>>();
  Map<String, Map<dynamic, dynamic>> ongoingSession = Map<String, Map<dynamic, dynamic>>();
  List<String> sortedSids = List<String>();

  StreamController<Map<String, Map<dynamic, dynamic>>> _sessionsController = StreamController<Map<String, Map<dynamic, dynamic>>>();
  Stream<Map<String, Map<dynamic, dynamic>>> onSessionChange;

  StreamController<Map<String, Map<dynamic, dynamic>>> _ongoingController = StreamController<Map<String, Map<dynamic, dynamic>>>();
  Stream<Map<String, Map<dynamic, dynamic>>> onOngoingChange;

  SessionUtil(this._fbUtil) {
    onSessionChange = _sessionsController.stream.asBroadcastStream();
    onOngoingChange = _ongoingController.stream.asBroadcastStream();

    _createSession = _func.getHttpsCallable(functionName: 'createSession');

    _fbDb.reference().child('sessions')..onChildAdded.listen((e) => _updateTransformer(e))..onChildChanged.listen((e) => _updateTransformer(e));

    _fbDb.reference().child('ongoing')..onChildAdded.listen((e) => _ongoingUpdateTransformer(e))..onChildChanged.listen((e) => _ongoingUpdateTransformer(e))..onChildRemoved.listen((e) => _ongoingDeleteTransformer(e));
  }

  void _updateTransformer(Event e) {
    sessions[e.snapshot.key.toString()] = e.snapshot.value;
    sessions[e.snapshot.key.toString()]['sid'] = e.snapshot.key;
    if (!sortedSids.contains(e.snapshot.key)) {
      sortedSids.add(e.snapshot.key);
      sortedSids.sort((p1, p2) => sessions[p2]['proposed_timestamp'] - sessions[p1]['proposed_timestamp']);
    }
    _sessionsController.sink.add(sessions);
  }

  void _ongoingUpdateTransformer(Event e) {
    ongoingSession[e.snapshot.key.toString()] = e.snapshot.value;
    _ongoingController.sink.add(ongoingSession);
  }

  void _ongoingDeleteTransformer(Event e) {
    ongoingSession.remove(e.snapshot.key);
    _ongoingController.sink.add(ongoingSession);
  }

  Future<void> changeOngoing(String uid, String pid, int value) async {
    int newVal;
    if (!ongoingSession.containsKey(uid)) {
      ongoingSession[uid] = Map();
      newVal = 0;
    }
    newVal ??= (ongoingSession[uid][pid] ?? 0);
    newVal += value;
    if (newVal >= 0) {
      await _fbDb.reference().child('ongoing/$uid').update({pid: newVal});
    }
  }

  Future<void> setEnabled(String uid, bool value) {
    if (!ongoingSession.containsKey(uid)) {
      ongoingSession[uid] = Map();
    }
    if (value == false) {
      return resetServerSession(uid);
    } else {
      return _fbDb.reference().child('ongoing/$uid').update({'enabled': value});
    }
  }

  Future<void> setOngoing(String uid, String pid, dynamic value) async {
    if (!ongoingSession.containsKey(uid)) {
      ongoingSession[uid] = Map();
    }
    await _fbDb.reference().child('ongoing/$uid').update({pid: value});
  }

  Future<void> setApproval(String sid, bool value) => _fbDb.reference().child('sessions/$sid/approval/${_fbUtil.currentUser.uid}').set(value);

  Future<void> uploadSession([dynamic session]) async => _createSession.call(session ?? ongoingSession);

  Future<void> resetServerSession([String uid]) async {
    if (uid != null) {
      return _fbDb.reference().child('ongoing/$uid').remove();
    } else {
      return _fbDb.reference().child('ongoing').remove();
    }
  }
}
