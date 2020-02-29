import 'dart:developer' as dev;

import 'package:bunti_client/util/PreferencesSingleton.dart';
import 'package:bunti_client/util/firebase/FirebaseSingleton.dart';
import 'package:bunti_client/widgets/Drawer.dart';
import 'package:bunti_client/widgets/UpdateDialog.dart';
import 'package:bunti_client/widgets/menus/Login.dart';
import 'package:bunti_client/widgets/tabs/DebugActions.dart';
import 'package:bunti_client/widgets/tabs/people/People.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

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

  final List<Tab> _tabs = <Tab>[
    Tab(text: 'Rimasti', icon: Icon(Icons.people)),
    Tab(text: 'Home', icon: Icon(Icons.home)),
    Tab(text: 'Altro', icon: Icon(Icons.control_point_duplicate)),
  ];

  String _proPicDownloadUrl = "";
  set setProPicUrl(String url) {
    dev.log(url);
    _proPicDownloadUrl = url;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      _fbUtil.initComplete.then((_) {
        _fbUtil.multiAuthStateChanged.listen((u) {
          if (u == null) {
            setState(() {
              _needsLogin = true;
            });
          }
        });
      });
      _fbUtil.storage.initComplete
          .then((_) => _fbUtil.storage.myPicUrl.then((url) => setState(() {
                setProPicUrl = url;
              })));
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
                  onTap: () {},
                  child: Padding(
                      padding:
                          EdgeInsets.symmetric(horizontal: 11, vertical: 5),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(99),
                        child: CachedNetworkImage(
                          imageUrl: _proPicDownloadUrl,
                          height: 35,
                          width: 35,
                          useOldImageOnUrlChange: true,
                          placeholder: (context, url) => IconButton(
                              icon: Icon(Icons.account_circle),
                              onPressed: null),
                        ),
                      )),
                )
              ],
            ),
            drawer: MyDrawer(),
            body: TabBarView(
                children: [PeoplePage(), Placeholder(), DebugActionsPage()]),
          ));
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
}
