import 'dart:async';
import 'dart:developer' as dev;

import 'package:bunti_client/util/Sqlite.dart';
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
                                          if ((prizeSn.data?.length ?? 0) > 0) {
                                            return ListView(
                                              children: List<Widget>.generate(
                                                  prizeSn.data.length,
                                                  (pI) => displayPrize(
                                                      uI, pI, prizeSn, sessSn)),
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

  int _getCounter(int uI, int pI) {
    return _fbUtil.sessions.sessions[_fbUtil.users.users.keys.elementAt(uI)] ==
            null
        ? 0
        : _fbUtil.sessions.sessions[_fbUtil.users.users.keys.elementAt(uI)]
                [_fbUtil.prizes.prizes.keys.elementAt(pI)] ??
            0;
  }

  String _safeGetCounter(
      int uI, int pI, AsyncSnapshot prizeSn, AsyncSnapshot sessSn) {
    return (sessSn.data[_fbUtil.users.users.keys.elementAt(uI)] == null
            ? 0
            : sessSn.data[_fbUtil.users.users.keys.elementAt(uI)]
                    [_fbUtil.prizes.prizes.keys.elementAt(pI)] ??
                0)
        .toString();
  }

  Widget displayPrize(
      int uI,
      int pI,
      AsyncSnapshot<Map<dynamic, dynamic>> prizeSn,
      AsyncSnapshot<Map<dynamic, dynamic>> sessSn) {
    return  ListTile(
          title: Text(prizeSn.data.values.elementAt(pI)['name'] ?? 'err'),
          subtitle: Text(
              "${prizeSn.data.values.elementAt(pI)['value'].toString()} ${prizeSn.data.values.elementAt(pI)['value'] == 1 ? "punto" : "punti"}" ??
                  'err'),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.end,
            children: <Widget>[
              IconButton(
                  icon: Icon(Icons.remove),
                  onPressed: prizeSn.data.values.elementAt(pI)['value'] == 0
                      ? () => setState(() {
                            _fbUtil.sessions.changeOngoingFromIndex(uI, pI, -1);
                          })
                      : null),
              Text(_safeGetCounter(uI, pI, prizeSn, sessSn)),
              IconButton(
                  icon: Icon(Icons.add),
                  onPressed: () => setState(() {
                        _fbUtil.sessions.changeOngoingFromIndex(uI, pI, 1);
                      }))
            ],
          ),
        );
  }
}
