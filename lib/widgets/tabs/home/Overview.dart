import 'dart:async';
import 'dart:developer' as dev;

import 'package:bunti_client/util/firebase/FirebaseSingleton.dart';
import 'package:bunti_client/widgets/ConfirmDialog.dart';
import 'package:flutter/material.dart';
import 'package:vibration/vibration.dart';

class OverviewPage extends StatefulWidget {
  @override
  _OverviewPageState createState() => _OverviewPageState();
}

class _OverviewPageState extends State<OverviewPage>
    with SingleTickerProviderStateMixin {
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
          backgroundColor: Colors.amber[600],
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
                        indicatorColor: Colors.amber[600],
                        indicatorPadding: EdgeInsets.symmetric(horizontal: 35),
                        tabs: List<Tab>.generate(
                            userSn.data.length,
                            (i) => Tab(
                                text: userSn.data.values.elementAt(i)['nick'])),
                        unselectedLabelColor: Colors.grey.shade500,
                      ),
                      Expanded(
                          child: StreamBuilder<Map<dynamic, dynamic>>(
                              stream: _fbUtil.prizes.onPrizeChange,
                              initialData: _fbUtil.prizes.prizes,
                              builder: (context, prizeSn) {
                                return StreamBuilder<Map<dynamic, dynamic>>(
                                    stream: _fbUtil.sessions.onOngoingChange,
                                    initialData: Map(),
                                    builder: (context, sessSn) {
                                      return TabBarView(
                                        children:
                                            List<Widget>.generate(tabsNo, (uI) {
                                          String uid =
                                              userSn.data.keys.elementAt(uI);
                                          if ((prizeSn.data?.length ?? 0) > 0) {
                                            return ListView(
                                              children: List<Widget>.generate(
                                                  prizeSn.data.length, (pI) {
                                                String pid = prizeSn.data.keys
                                                    .elementAt(uI);
                                                Map<dynamic, dynamic> prize =
                                                    prizeSn.data.values
                                                        .elementAt(pI);
                                                return ListTile(
                                                  title: Text(
                                                      prize['name'] ?? 'err'),
                                                  subtitle: Text(_getSubt(
                                                      prize['value'],
                                                      prize['custom_subt'])),
                                                  trailing: _getTrailing(
                                                      uid, pid, prize, sessSn),
                                                );
                                              }),
                                            );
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

  dynamic _getCounter(String uid, String pid, AsyncSnapshot sessSn) {
    return sessSn.data[uid] == null ? null : sessSn.data[uid][pid] ?? null;
  }

  String _getSubt(int value, String custom_subt) {
    dev.log(value.toString());
    if (value != null) {
      return "${value.toString() + ' ' + (value == 1 ? "punto" : "punti")}";
    } else {
      return custom_subt ?? '';
    }
  }

  Widget _getTrailing(String uid, String pid, Map<dynamic, dynamic> prize,
      AsyncSnapshot<Map> sessSn) {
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
        value: _getCounter(uid, pid, sessSn) ?? false,
        onChanged: (val) {
          _fbUtil.sessions
              .setOngoing(uid, pid, val, exclusive: prize['exclusive']);
        },
      );
    }
  }
}
