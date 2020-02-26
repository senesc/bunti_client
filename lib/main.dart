import 'dart:async';
import 'dart:developer' as dev;
import 'package:bunti_client/widgets/Drawer.dart';
import 'package:bunti_client/widgets/Home.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'util/FirebaseSingleton.dart';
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
  final FirebaseUtil _fbUtil = FirebaseUtil.getInstance();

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
    });
  }

  @override
  Widget build(BuildContext context) {
    /*return FutureBuilder(
      future: _fbUtil.initUser,
      builder: (context, initSn) {
        if (initSn.hasData) {
          dev.log('has data');
          return StreamBuilder<FirebaseUser>(
            stream: initSn.data,
            builder: (context, snapshot) {
              if (snapshot.data == null) {
                WidgetsBinding.instance.addPostFrameCallback((_) async {
                  if (snapshot.data == null &&
                          (_hasLoggedIn == null || _hasLoggedIn is! Future) ||
                      _hasLoggedIn == false) {
                    _hasLoggedIn = Navigator.push(context,
                        MaterialPageRoute(builder: (context) => LoginPage()));
                  }
                });
                return Container(
                  color: Colors.white,
                  child: Center(child: CircularProgressIndicator()),
                );
              } else {
                return Scaffold(
                  appBar: AppBar(
                    title: Text("🅱unti della Tom🅱ola"),
                    centerTitle: true,
                  ),
                  drawer: MyDrawer(),
                  body: HomePage(),
                );
              }
            },
          );
        } else {
          return SafeArea(
              child: Scaffold(
            body: Container(
                child: Center(
              child: Column(
                  children: [CircularProgressIndicator(), Text('Loading...')]),
            )),
          ));
        }
      },
    );*/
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
}
