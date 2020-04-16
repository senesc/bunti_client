import 'dart:async';
import 'dart:developer' as dev;

import 'package:bunti_client/util/PreferencesSingleton.dart';
import 'package:bunti_client/util/firebase/FirebaseSingleton.dart';
import 'package:bunti_client/widgets/Drawer.dart';
import 'package:bunti_client/widgets/UpdateDialog.dart';
import 'package:bunti_client/widgets/menus/Login.dart';
import 'package:bunti_client/widgets/menus/Profile.dart';
import 'package:bunti_client/widgets/tabs/DebugActions.dart';
import 'package:bunti_client/widgets/tabs/home/Overview.dart';
import 'package:bunti_client/widgets/tabs/people/People.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_phoenix/flutter_phoenix.dart';

void main() => runApp(Phoenix(child: MyApp()));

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
  bool _needsLogin;
  bool _dontShowAgain = false;
  Future<bool> _loginProgress;
  final FirebaseUtil _fbUtil = FirebaseUtil.getInstance();
  final PreferencesUtil _prefUtil = PreferencesUtil.getInstance;

  int index = 1;
  List<Color> _accents = [
    Colors.blue[800],
    Colors.amber[600],
    Colors.green[600]
  ];
  Color _currentAccent;

  String proPicUrl;
  StreamSubscription _userSub;

  @override
  void initState() {
    super.initState();
    _currentAccent = _accents[index];

    _userSub = _fbUtil.users.onUserChange.listen((users) {
      if (users[_fbUtil.currentUser.uid]['profile_pic_url'] != proPicUrl) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          setState(() {
            proPicUrl = users[_fbUtil.currentUser.uid]['profile_pic_url'];
          });
        });
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      //put everything outside this as singular postfcbk
      _fbUtil.initComplete.then((_) {
        setState(() {
          _needsLogin = _fbUtil.currentUser == null;
        });
        if (_needsLogin) {
          _showLoginPage();
        }
        _fbUtil.onAuthStateChanged.listen((u) {
          setState(() {
            _needsLogin = u == null;
          });
          if (_needsLogin) {
            _showLoginPage();
          }
        });
      });
      _prefUtil.initComplete.then((_) async {
        if (_prefUtil.lastVersion < _prefUtil.currentVersion) {
          _dontShowAgain = false;
          _prefUtil.setDontShowAgain(false);
        }
        if (!_prefUtil.getDontShowAgain() &&
            await _fbUtil.getConfig('latest_version_buildnumber') >
                _prefUtil.currentVersion) {
          _showUpdateDialog(await _fbUtil.getConfig('latest_version_name'));
        }
      });
    });
  }

  @override
  void dispose() {
    _userSub.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_needsLogin == false) {
      return Scaffold(
        appBar: AppBar(
          backgroundColor: _currentAccent,
          title: Text("🅱unti della Tom🅱ola"),
          centerTitle: true,
          actions: <Widget>[
            InkWell(
                onTap: () {
                  Navigator.push(context,
                      MaterialPageRoute(builder: (context) => ProfilePage()));
                },
                child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    child: ClipOval(
                      child: CachedNetworkImage(
                        imageUrl: proPicUrl ?? '',
                        height: 32,
                        width: 32,
                        useOldImageOnUrlChange: true,
                        placeholder: (context, url) => IconButton(
                            icon: Icon(Icons.account_circle), onPressed: null),
                      ),
                    )))
          ],
        ),
        drawer: MyDrawer(),
        bottomNavigationBar: BottomNavigationBar(
          items: <BottomNavigationBarItem>[
            BottomNavigationBarItem(
                title: Text('Rimasti'),
                icon: Icon(Icons.people),
                backgroundColor: _currentAccent),
            BottomNavigationBarItem(
                title: Text('Home'),
                icon: Icon(Icons.home),
                backgroundColor: _currentAccent),
            BottomNavigationBarItem(
                title: Text('Altro'),
                icon: Icon(Icons.control_point_duplicate),
                backgroundColor: _currentAccent),
          ],
          currentIndex: index,
          onTap: (i) => setState(() {
            index = i;
            _currentAccent = _accents[i];
          }),
          type: BottomNavigationBarType.shifting,
        ),
        body: [PeoplePage(), OverviewPage(), DebugActionsPage()][index],
      );
    }
    return SafeArea(
        child: Container(
      color: Colors.white,
      child: Center(
        child: CircularProgressIndicator(),
      ),
    ));
  }

  void _showUpdateDialog(String versionName) {
    showDialog(
        context: context,
        builder: (context) => UpdateDialog(
              onValueChange: _onValueChange,
              initialValue: _dontShowAgain,
              newVersion: versionName,
            ));
  }

  void _onValueChange(bool value) {
    setState(() {
      _dontShowAgain = value;
    });
  }

  _showLoginPage() {
    _loginProgress = Navigator.push<bool>(
        context, MaterialPageRoute(builder: (context) => LoginPage()));
    _loginProgress.then((v) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!v) {
          _showLoginPage();
        }
        setState(() {
          _needsLogin = !v;
        });
      });
    });
  }
}
