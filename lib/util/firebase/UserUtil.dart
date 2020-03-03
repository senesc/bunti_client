import 'dart:developer' as dev;

import 'package:bunti_client/util/firebase/FirebaseSingleton.dart';
import 'package:firebase_database/firebase_database.dart';

class UserUtil {
  final FirebaseUtil _fbUtil;
  final FirebaseDatabase _db = FirebaseDatabase.instance;
  Future<bool> initComplete;

  List<String> _userIds;
  List<Map<dynamic, dynamic>> users;
  Stream<List<Map<dynamic, dynamic>>> _userStream;
  Stream<List<Map<dynamic, dynamic>>> get onUserUpdate {
    _userStream ??= _db
        .reference()
        .child('users')
        .onChildChanged
        .map<List<Map<dynamic, dynamic>>>(_updateEventToList)
        .asBroadcastStream();
    return _userStream;
  }

  UserUtil(this._fbUtil) {
    initComplete = Future(() async {
      await _fbUtil.initComplete;
      _fbUtil.onAuthStateChanged.listen((u) {
        initComplete = Future(() async {
          await _fbUtil.initComplete;
          users = await getUsers();
          return true;
        });
      });
      users = await getUsers();
      return _fbUtil.currentUser != null;
    });
  }

  Future<List<Map<dynamic, dynamic>>> getUsers() async {
    try {
      Map<String, dynamic> data = Map<String, dynamic>.from(
          (await _db.reference().child('users').once()).value);
      _userIds = List<String>.from(data.keys.toList());
      data.forEach((k, v) async {
        v['uid'] = k;
        v['name'] ??= 'default';
        v['score'] ??= -1;
        v['mvp_count'] ??= -1;
        v['signup_date'] ??= 0;
        v['profile_pic_url'] = await _fbUtil.storage.getProfilePic(k);
      });
      return List<Map<dynamic, dynamic>>.from(data.values.toList());
    } catch (e) {
      return null;
    }
  }

  List<Map<dynamic, dynamic>> _updateEventToList(Event e) {
    try {
      dev.log(e.snapshot.key);
      String chUid = e.snapshot.key;
      Map<dynamic, dynamic> chUs =
          users.singleWhere((u) => u['uid'] == chUid, orElse: () {
        _userIds.add(chUid);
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
      chUs.addAll(e.snapshot.value);
    } catch (ex) {
      dev.log(ex.toString());
    }
    return users;
  }

  Future<void> updateName(String name) =>
      _db.reference().child('users/${_fbUtil.currentUser.uid}/name').set(name);

  Future<void> updateNick(String nick) =>
      _db.reference().child('users/${_fbUtil.currentUser.uid}/nick').set(nick);
}
