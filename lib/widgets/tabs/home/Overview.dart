import 'dart:async';
import 'dart:developer' as dev;

import 'package:bunti_client/util/firebase/FirebaseSingleton.dart';
import 'package:bunti_client/widgets/ConfirmDialog.dart';
import 'package:flutter/material.dart';
import 'package:vibration/vibration.dart';

import '../../../util/MyColors.dart';

class OverviewPage extends StatefulWidget {
  @override
  _OverviewPageState createState() => _OverviewPageState();
}

class _OverviewPageState extends State<OverviewPage> with SingleTickerProviderStateMixin {
  FirebaseUtil _fbUtil = FirebaseUtil.getInstance();

  int tabsNo;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () async {
            _fbUtil.sessions.uploadSession();
            Vibration.vibrate();
          },
          label: Text('Chiudi'),
          icon: Icon(Icons.done),
          backgroundColor: MyColors.mainScreenColors[1],
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
        body: StreamBuilder(
            stream: _fbUtil.users.onUserChange,
            initialData: _fbUtil.users.users,
            builder: (context, userSn) {
              if (userSn.hasData) {
                return DefaultTabController(
                  length: tabsNo = userSn.data.length,
                  child: Column(
                    children: <Widget>[
                      TabBar(
                        labelColor: Colors.black,
                        indicatorColor: MyColors.mainScreenColors[1],
                        indicatorPadding: EdgeInsets.symmetric(horizontal: 35),
                        tabs: List<Tab>.generate(userSn.data.length, (i) => Tab(text: userSn.data.values.elementAt(i)['nick'])),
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
                                          String uid = userSn.data.keys.elementAt(uI);
                                          if ((prizeSn.data?.length ?? 0) > 0) {
                                            return ListView(children: _buildList(uid, prizeSn, sessSn));
                                          } else {
                                            return Center(
                                              child: Text('Nessun premio'),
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
    if (((sessSn.data[uid] ?? Map())['enabled'] ?? false)) {
      list = List<Widget>.generate(prizeSn.data.length, (pI) {
        Map<dynamic, dynamic> prize = prizeSn.data[_fbUtil.prizes.sortedPids[pI]];
        return ListTile(
          title: Text(prize['name'] ?? 'err'),
          subtitle: _getSubtText(prize['value'], prize['custom_subt']),
          trailing: _getTrailing(uid, prize['pid'], prize, sessSn),
        );
      });
    }
    list ??= List<Widget>();
    list.insert(
        0,
        ListTile(
            title: Text('Partecipa?'), //TODO reset user session on disable (after confirm dialog)
            trailing: Switch(
              activeColor: MyColors.mainScreenColors[1],
              value: (sessSn.data[uid] ?? Map())['enabled'] ?? false,
              onChanged: (nv) => _fbUtil.sessions.setEnabled(uid, nv),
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
    }
  }
}
