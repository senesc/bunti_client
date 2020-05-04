import 'dart:async';

import 'package:flutter/material.dart';
import 'package:vibration/vibration.dart';

import '../../../util/MyColors.dart';
import '../../../util/firebase/FirebaseSingleton.dart';
import '../../ConfirmDialog.dart';
import '../../ManDialog.dart';

class OverviewPage extends StatefulWidget {
  @override
  _OverviewPageState createState() => _OverviewPageState();
}

class _OverviewPageState extends State<OverviewPage> with SingleTickerProviderStateMixin {
  FirebaseUtil _fbUtil = FirebaseUtil.getInstance();

  List<StreamSubscription> _subs = List<StreamSubscription>();
  int tabsNo;

  @override
  void initState() {
    tabsNo = _fbUtil.users.users?.length;
    _subs.add(_fbUtil.users.onUserChange.listen((u) {
      if (u.length != tabsNo) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          setState(() {
            tabsNo = _fbUtil.users.users.length;
          });
        });
      }
    }));
    super.initState();
  }

  @override
  void dispose() {
    _subs.forEach((sub) async => await sub.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () async {
            Iterable<MapEntry> participants = _fbUtil.sessions.ongoingSession.entries.where((usS) => usS.value.entries.any((prS) => (prS.key == 'enabled' && prS.value == true)));
            if (participants.length == 0) {
              Scaffold.of(context).showSnackBar(SnackBar(
                content: Text('Sessione vuota'),
                behavior: SnackBarBehavior.fixed,
                duration: Duration(seconds: 1),
              ));
            } else if (participants.length < 3) {
              //TODO change to 3 for production
              Scaffold.of(context).showSnackBar(SnackBar(
                content: Text('Devono esserci almeno tre partecipanti'),
                behavior: SnackBarBehavior.fixed,
                duration: Duration(seconds: 1),
              ));
            } else {
              _fbUtil.sessions.ongoingSession.forEach((k, v) {
                v.removeWhere((k, v) => v == 0);
              });
              _fbUtil.sessions.uploadSession();
              Vibration.vibrate();
            }
          },
          label: Text('Chiudi'),
          icon: Icon(Icons.done),
          backgroundColor: MyColors.mainScreenColors[1],
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
        body: Builder(builder: (context) {
          if (_fbUtil.users.users != null && _fbUtil.users.users.length > 1) {
            return DefaultTabController(
              length: tabsNo,
              child: Column(
                children: <Widget>[
                  TabBar(
                    labelColor: Colors.black,
                    indicatorColor: MyColors.mainScreenColors[1],
                    indicatorPadding: EdgeInsets.symmetric(horizontal: 35),
                    tabs: List<Tab>.generate(_fbUtil.users.users.length, (i) => Tab(text: _fbUtil.users.users.values.elementAt(i)['nick'])),
                    unselectedLabelColor: Colors.grey.shade500,
                  ),
                  Expanded(
                      child: StreamBuilder<Map>(
                          stream: _fbUtil.prizes.onPrizeChange,
                          initialData: _fbUtil.prizes.prizes,
                          builder: (context, prizeSn) {
                            return StreamBuilder<Map>(
                                stream: _fbUtil.sessions.onOngoingChange,
                                initialData: _fbUtil.sessions.ongoingSession,
                                builder: (context, sessSn) {
                                  return TabBarView(
                                    children: List<Widget>.generate(tabsNo, (uI) {
                                      String uid = _fbUtil.users.users.keys.elementAt(uI);
                                      if ((prizeSn.data?.length ?? 0) > 0) {
                                        return ListView(physics: BouncingScrollPhysics(), children: _buildList(uid, prizeSn, sessSn));
                                      } else {
                                        return Center(
                                          child: Text('Caricamento'),
                                        );
                                      }
                                    }),
                                  );
                                });
                          }))
                ],
              ),
            );
          } else {
            return Center(
              child: CircularProgressIndicator(),
            );
          }
        }));
  }

  List<Widget> _buildList(String uid, AsyncSnapshot<Map> prizeSn, AsyncSnapshot<Map> sessSn) {
    List<Widget> list;
    Map<int, String> dividersData = Map<int, String>();
    String cat;
    if (((sessSn.data[uid] ?? Map())['enabled'] ?? false)) {
      list = List<Widget>.generate(prizeSn.data.length, (pI) {
        Map<dynamic, dynamic> prize = prizeSn.data[_fbUtil.prizes.sortedPids[pI]];
        if (prize['category'] != null && cat != prize['category']) {
          dividersData[pI + dividersData.length] = prize['category'];
          cat = prize['category'];
        }
        return ListTile(
            title: Text(prize['name'] ?? 'err'),
            subtitle: _getSubtText(prize['value'], prize['custom_subt']),
            trailing: _getTrailing(uid, prize['pid'], prize, sessSn),
            leading: Container(
              height: 48,
              width: 48,
              child: (prize['hasManual'] ?? false)
                  ? IconButton(
                      icon: Icon(Icons.help_outline),
                      onPressed: () => showDialog(
                          context: context,
                          builder: (context) => ManDialog(
                                keyword: prize['pid'],
                              )))
                  : null,
            ));
      });
      dividersData.forEach((i, txt) {
        list.insert(
            i,
            Container(
              color: Colors.grey.shade300,
              height: 35,
              padding: EdgeInsets.symmetric(horizontal: 16),
              alignment: Alignment.centerLeft,
              child: Text(
                txt?.toUpperCase() ?? 'null cat',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: Colors.grey.shade700),
              ),
            ));
      });
    }
    list ??= List<Widget>();
    list.insert(
        0,
        ListTile(
            title: Text('Partecipa?'),
            leading: IconButton(
                icon: Icon(Icons.help_outline),
                onPressed: () => showDialog(
                    context: context,
                    builder: (context) => ManDialog(
                          keyword: 'participants',
                        ))),
            trailing: Switch(
              activeColor: MyColors.mainScreenColors[1],
              value: (sessSn.data[uid] ?? Map())['enabled'] ?? false,
              onChanged: (nv) async {
                if (!nv && (sessSn.data[uid] ?? Map()).entries.any((en) => en.keyword != 'enabled')) {
                  var c = await showDialog<bool>(
                      context: context,
                      builder: (context) => ConfirmDialog(
                            title: "Sei sicuro?",
                            description: "Stai per resettare la sessione di ${_fbUtil.users.users[uid]['name']}",
                          ));
                  if (!c ?? true) {
                    return;
                  }
                }
                await _fbUtil.sessions.setEnabled(uid, nv);
                setState(() {});
              },
            )));
    return list;
  }

  dynamic _getCounter(String uid, String pid, AsyncSnapshot sessSn) => sessSn.data[uid] == null ? null : sessSn.data[uid][pid] ?? null;

  Widget _getSubtText(int value, String customSubt) {
    if (value != null) {
      return Text("${value.toString() + ' ' + (value == 1 ? "punto" : "punti")}");
    } else if (customSubt != null) {
      return Text(customSubt);
    } else {
      return null;
    }
  }

  Widget _getTrailing(String uid, String pid, Map<dynamic, dynamic> prize, AsyncSnapshot<Map> sessSn) {
    if (prize['type'] == 'counter') {
      return Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.end,
        children: <Widget>[
          IconButton(
            icon: Icon(Icons.remove),
            onPressed: () => setState(() {
              _fbUtil.sessions.changeOngoing(uid, pid, -1);
            }),
          ),
          Text((_getCounter(uid, pid, sessSn) ?? 0).toString()),
          IconButton(
              icon: Icon(Icons.add),
              onPressed: () => setState(() {
                    _fbUtil.sessions.changeOngoing(uid, pid, 1);
                  }))
        ],
      );
    } else if (prize['type'] == 'bool') {
      return Switch(
        activeColor: MyColors.mainScreenColors[1],
        value: _getCounter(uid, pid, sessSn) ?? false,
        onChanged: (val) {
          _fbUtil.sessions.setOngoing(uid, pid, val);
        },
      );
    } else {
      return null;
    }
  }
}
