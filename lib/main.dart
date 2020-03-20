import 'dart:developer' as dev;

import 'package:bunti_client/util/PreferencesSingleton.dart';
import 'package:bunti_client/util/Sqlite.dart';
import 'package:bunti_client/util/firebase/FirebaseSingleton.dart';
import 'package:bunti_client/widgets/Drawer.dart';
import 'package:bunti_client/widgets/UpdateDialog.dart';
import 'package:bunti_client/widgets/menus/Login.dart';
import 'package:bunti_client/widgets/menus/Profile.dart';
import 'package:bunti_client/widgets/tabs/DebugActions.dart';
import 'package:bunti_client/widgets/tabs/home/Overview.dart';
import 'package:bunti_client/widgets/tabs/people/People.dart';
import 'package:cached_network_image/cached_network_image.dart';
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
  final SqlSingleton _sql = SqlSingleton.instance;

  final List<Tab> _tabs = <Tab>[
    Tab(text: 'Rimasti', icon: Icon(Icons.people)),
    Tab(text: 'Home', icon: Icon(Icons.home)),
    Tab(text: 'Altro', icon: Icon(Icons.control_point_duplicate)),
  ];

  String proPicUrl;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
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
      _fbUtil.storage.initComplete.then((_) {
        if (!_needsLogin) {
          _fbUtil.storage.onPicEdit.listen((url) {
            setState(() {
              proPicUrl = url;
            });
          });
        }
      });
      _prefUtil.initComplete.then((_) async {
        if (_prefUtil.lastVersion < _prefUtil.currentVersion) {
          _dontShowAgain = false;
          _prefUtil.setDontShowAgain(false);
        }
        if (!_prefUtil.getDontShowAgain() &&
            await _fbUtil.getLatestBuildNumber() > _prefUtil.currentVersion) {
          _showUpdateDialog(await _fbUtil.getLatestBuildName());
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_needsLogin == false) {
      return DefaultTabController(
          length: _tabs.length,
          initialIndex: 1,
          child: Scaffold(
            appBar: AppBar(
              title: Text("🅱unti della Tom🅱ola"),
              centerTitle: true,
              bottom: TabBar(tabs: _tabs),
              actions: <Widget>[
                InkWell(
                  onTap: () {
                    Navigator.push(context,
                        MaterialPageRoute(builder: (context) => ProfilePage()));
                  },
                  child: StreamBuilder(
                    stream: _fbUtil.storage.onPicEdit,
                    initialData: _fbUtil.storage.myPicUrl ?? '',
                    builder: (context, snapshot) {
                      if (snapshot.hasData) {
                        return Padding(
                            padding: EdgeInsets.symmetric(
                                horizontal: 12, vertical: 4),
                            child: ClipOval(
                              child: CachedNetworkImage(
                                imageUrl: proPicUrl ?? '',
                                height: 32,
                                width: 32,
                                useOldImageOnUrlChange: true,
                                placeholder: (context, url) => IconButton(
                                    icon: Icon(Icons.account_circle),
                                    onPressed: null),
                              ),
                            ));
                      } else {
                        return Padding(
                          padding: EdgeInsets.symmetric(horizontal: 12),
                          child: Icon(Icons.account_circle),
                        );
                      }
                    },
                  ),
                )
              ],
            ),
            drawer: MyDrawer(),
            body: TabBarView(
                children: [PeoplePage(), OverviewPage(), DebugActionsPage()]),
          ));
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
