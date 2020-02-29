import 'package:bunti_client/util/firebase/FirebaseSingleton.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class MyDrawer extends StatelessWidget {
  final FirebaseUtil _fbUtil = FirebaseUtil.getInstance();

  @override
  Widget build(BuildContext context) {
    return Drawer(
        child: SafeArea(
      child: Column(
        children: <Widget>[
          StreamBuilder<FirebaseUser>(
              stream: _fbUtil.multiAuthStateChanged,
              initialData: null,
              builder: (context, snapshot) {
                return Container(
                  height: 250,
                  alignment: Alignment.bottomLeft,
                  child: ListTile(
                    leading: Icon(Icons.account_circle),
                    title: Text(snapshot.data?.email ?? "work in progress"),
                  ),
                );
              }),
          ListTile(title: Text("Test"), leading: Icon(Icons.adb))
        ],
      ),
    ));
  }
}
