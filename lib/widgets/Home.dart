import 'package:bunti_client/util/FirebaseSingleton.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

enum AuthStatus {
  NOT_DETERMINED,
  NOT_LOGGED_IN,
  LOGGED_IN,
}

class HomePage extends StatefulWidget {
  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final FirebaseUtil _fbUtil = FirebaseUtil.getInstance();

  @override
  Widget build(BuildContext context) {
    return Container(child: showActions());
  }

  Widget showActions() => Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          OutlineButton(
            child: Text("Log out"),
            onPressed: () => _fbUtil.signOut(),
          ),
          Spacer(),
          Text('Cose di debug - non toccare pls'),
          OutlineButton(
              onPressed: () async {
                _fbUtil.createPrize();
              },
              child: Text("Create prize")),
        ],
      );
}
