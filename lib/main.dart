import 'dart:developer' as dev;
import 'package:bunti_client/widgets/Drawer.dart';
import 'package:bunti_client/widgets/Home.dart';
import 'package:bunti_client/widgets/UpdateDialog.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import 'util/FirebaseSingleton.dart';
import 'util/PreferencesSingleton.dart';
import 'widgets/Login.dart';

void main() => runApp(MyApp());

class MyApp extends StatelessWidget {
  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: MainPage(),
    );
  }
}

class MainPage extends StatefulWidget {
  MainPage({Key key}) : super(key: key);

  @override
  _MainPageState createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  bool _loginOngoing = false;
  bool _needsLogin;
  bool _dontShowAgain = false;
  final FirebaseUtil _fbUtil = FirebaseUtil.getInstance();
  final PreferencesUtil _prefUtil = PreferencesUtil.getInstance;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      _fbUtil.multiAuthStateChanged.listen((u) {
        if (u == null) {
          setState(() {
            _needsLogin = true;
          });
        }
      });
      await _prefUtil.initComplete;
      if (_prefUtil.lastVersion < _prefUtil.currentVersion) {
        _dontShowAgain = false;
        _prefUtil.setDontShowAgain(false);
      }
      if (!_prefUtil.getDontShowAgain() &&
          await _fbUtil.getLatestBuildNumber() > _prefUtil.currentVersion) {
        _showUpdateDialog();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_needsLogin == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        _fbUtil.initComplete.then((_) {
          setState(() {
            _needsLogin = (_fbUtil.currentUser == null);
          });
        });
      });
      return SafeArea(
          child: Scaffold(
        body: Container(
            child: Center(
          child: Column(
              children: [CircularProgressIndicator(), Text('Loading...')]),
        )),
      ));
    } else if (_needsLogin == true && !_loginOngoing) {
      _loginOngoing = true;
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (await Navigator.push(context,
                MaterialPageRoute(builder: (context) => LoginPage())) ??
            false) {
          _needsLogin = false;
        }
        _loginOngoing = false;
      });
      return SafeArea(
          child: Container(
        color: Colors.white,
        child: Center(
          child: CircularProgressIndicator(),
        ),
      ));
    } else if (_needsLogin == false) {
      return Scaffold(
        appBar: AppBar(
          title: Text("🅱unti della Tom🅱ola"),
          centerTitle: true,
        ),
        drawer: MyDrawer(),
        body: HomePage(),
      );
    } else {
      return SafeArea(
          child: Container(
        color: Colors.white,
        child: Center(
          child: CircularProgressIndicator(),
        ),
      ));
    }
  }

  void _showUpdateDialog() {
    showDialog(
        context: context,
        builder: (context) => UpdateDialog(
            onValueChange: _onValueChange, initialValue: _dontShowAgain));
  }

  void _onValueChange(bool value) {
    setState(() {
      _dontShowAgain = value;
    });
  }
}
