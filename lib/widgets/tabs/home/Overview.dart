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
                                                  (pI) => ListTile(
                                                        title: Text(prizeSn
                                                                    .data.values
                                                                    .elementAt(
                                                                        pI)[
                                                                'name'] ??
                                                            'err'),
                                                        subtitle: Text(_getSubt(
                                                            prizeSn.data.values
                                                                    .elementAt(
                                                                        pI)[
                                                                'value'],
                                                            prizeSn.data.values
                                                                    .elementAt(
                                                                        pI)[
                                                                'custom_subt'])),
                                                        trailing: _getTrailing(
                                                            uI,
                                                            pI,
                                                            prizeSn,
                                                            sessSn),
                                                      )),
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

  dynamic _getCounter(
      int uI, int pI, AsyncSnapshot prizeSn, AsyncSnapshot sessSn) {
    return (sessSn.data[_fbUtil.users.users.keys.elementAt(uI)] == null
        ? null
        : sessSn.data[_fbUtil.users.users.keys.elementAt(uI)]
                [_fbUtil.prizes.prizes.keys.elementAt(pI)] ??
            null);
  }

  String _getSubt(int value, String custom_subt) {
    dev.log(value.toString());
    if (value != null) {
      return "${value.toString() + ' ' + (value == 1 ? "punto" : "punti")}";
    } else {
      return custom_subt ?? '';
    }
  }

  Widget _getTrailing(
      int uI, int pI, AsyncSnapshot<Map> prizeSn, AsyncSnapshot<Map> sessSn) {
    Map prize = prizeSn.data.values.elementAt(pI);
    if (prize['type'] == 'counter') {
      return Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.end,
        children: <Widget>[
          IconButton(
            icon: Icon(Icons.remove),
            onPressed: () => setState(() {
              _fbUtil.sessions.changeOngoingFromIndex(uI, pI, -1);
            }),
          ),
          Text((_getCounter(uI, pI, prizeSn, sessSn) ?? 0).toString()),
          IconButton(
              icon: Icon(Icons.add),
              onPressed: () => setState(() {
                    _fbUtil.sessions.changeOngoingFromIndex(uI, pI, 1);
                  }))
        ],
      );
    } else if (prize['type'] == 'bool') {
      return Switch(
        value: _getCounter(uI, pI, prizeSn, sessSn) ?? false,
        onChanged: (val) {
          _fbUtil.sessions
              .setOngoingFromIndex(uI, pI, val, exclusive: prize['exclusive']);
        },
      );
    }
  }
}
