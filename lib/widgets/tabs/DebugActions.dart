import 'package:bunti_client/util/firebase/FirebaseSingleton.dart';
import 'package:flutter/material.dart';

enum AuthStatus {
  NOT_DETERMINED,
  NOT_LOGGED_IN,
  LOGGED_IN,
}

class DebugActionsPage extends StatefulWidget {
  @override
  _DebugActionsPageState createState() => _DebugActionsPageState();
}

class _DebugActionsPageState extends State<DebugActionsPage> {
  final FirebaseUtil _fbUtil = FirebaseUtil.getInstance();

  @override
  Widget build(BuildContext context) {
    return Container(child: showActions());
  }

  Widget showActions() => Center();
}
