import 'dart:async';
import 'dart:developer' as dev;

import 'package:bunti_client/util/firebase/FirebaseSingleton.dart';
import 'package:firebase_database/firebase_database.dart';

class UserUtil {
  final FirebaseUtil _fbUtil;
  final FirebaseDatabase _db = FirebaseDatabase.instance;
  Future<bool> initComplete;

  StreamController<Map<dynamic, dynamic>> _mainController =
      StreamController<Map<dynamic, dynamic>>();
  Stream<Map<dynamic, dynamic>> onUserChange;
  StreamController<Map<dynamic, dynamic>> _addController =
      StreamController<Map<dynamic, dynamic>>();
  Stream<Map<dynamic, dynamic>> onUserAdd;
  StreamController<Map<dynamic, dynamic>> _updateController =
      StreamController<Map<dynamic, dynamic>>();
  Stream<Map<dynamic, dynamic>> onUserUpdate;

  Map<dynamic, dynamic> users = Map();

  UserUtil(this._fbUtil) {
    onUserChange = _mainController.stream.asBroadcastStream();
    onUserUpdate = _updateController.stream.asBroadcastStream();
    onUserAdd = _addController.stream.asBroadcastStream();

    initComplete = Future(() async {
      await _fbUtil.initComplete;
      _db
          .reference()
          .child('users')
          .onChildAdded
          .listen((e) => _updateTransformer(e, true));
      _db
          .reference()
          .child('users')
          .onChildChanged
          .listen((e) => _updateTransformer(e, false));
      return true;
    });
  }

  /*Future<Map<dynamic, dynamic>> _getUsers() async {
    try {
      Map<dynamic, dynamic> data = Map<dynamic, dynamic>.from(
          (await _db.reference().child('users').once()).value);
      data.forEach((k, v) async {
        v['name'] ??= 'default';
        v['score'] ??= -1;
        v['mvp_count'] ??= -1;
        v['signup_date'] ??= 0;
        v['profile_pic_url'] = await _fbUtil.storage.getProfilePic(k);
      });
      return Map<dynamic, dynamic>.from(data);
    } catch (e) {
      return null;
    }
  }

  List<Map<dynamic, dynamic>> _updateEventToList(Event e) {
    try {
      dev.log(e.snapshot.key);
      String chUid = e.snapshot.key;
      Map<dynamic, dynamic> chUs =
          users.pu((u) => u['uid'] == chUid, orElse: () {
        Map nu = e.snapshot.value;
        nu['uid'] = chUid;
        nu['name'] ??= 'default';
        nu['score'] ??= -1;
        nu['mvp_count'] ??= -1;
        nu['signup_date'] ??= 0;
        users.add(nu);
        return nu;
      });
      dev.log(chUs.toString());
    } catch (ex) {
      dev.log(ex.toString());
    }
    return users;
  }*/

  Future<void> updateName(String name) =>
      _db.reference().child('users/${_fbUtil.currentUser.uid}/name').set(name);
  Future<void> updateNick(String nick) =>
      _db.reference().child('users/${_fbUtil.currentUser.uid}/nick').set(nick);

  void _updateTransformer(Event e, bool isNew) async {
    dev.log('u:' + users.values.toString());
    if (isNew) {
      users[e.snapshot.key] = e.snapshot.value;
      users[e.snapshot.key]['profile_pic_url'] =
          await _fbUtil.storage.getProfilePic(e.snapshot.key);
      _addController.sink.add({e.snapshot.key: e.snapshot.value});
    } else {
      users[e.snapshot.key] = e.snapshot.value;
    }
    dev.log('u:' + users.values.toString());
    _mainController.sink.add(users);
  }
}
