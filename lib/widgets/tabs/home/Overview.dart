import 'dart:async';
import 'dart:developer' as dev;

import 'package:bunti_client/util/Sqlite.dart';
import 'package:bunti_client/util/firebase/FirebaseSingleton.dart';
import 'package:flutter/material.dart';

class OverviewPage extends StatefulWidget {
  @override
  _OverviewPageState createState() => _OverviewPageState();
}

class _OverviewPageState extends State<OverviewPage>
    with SingleTickerProviderStateMixin {
  FirebaseUtil _fbUtil = FirebaseUtil.getInstance();
  SqlSingleton _sql = SqlSingleton.instance;

  int tabsNo;

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        floatingActionButton: FloatingActionButton.extended(
          onPressed: null,
          label: Text('Chiudi'),
          icon: Icon(Icons.done),
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
        persistentFooterButtons: <Widget>[
          IconButton(
            icon: Icon(Icons.settings_backup_restore),
            onPressed: null,
            tooltip: 'Azzera tutto',
          )
        ],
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
                                return TabBarView(
                                  children: List<Widget>.generate(tabsNo, (uI) {
                                    if (prizeSn.data?.length > 0) {
                                      return ListView(
                                        children: List<Widget>.generate(
                                            prizeSn.data.length, (pI) {
                                          return ListTile(
                                            title: Text(prizeSn.data.values
                                                    .elementAt(pI)['name'] ??
                                                'err'),
                                            subtitle: Text(prizeSn.data.values
                                                    .elementAt(pI)['value']
                                                    .toString() ??
                                                'err'),
                                            trailing: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              mainAxisAlignment:
                                                  MainAxisAlignment.end,
                                              children: <Widget>[
                                                IconButton(
                                                    icon: Icon(Icons.remove),
                                                    onPressed: () =>
                                                        setState(() {
                                                          _sql.changeValueFromIndex(
                                                              uI, pI, -1);
                                                        })),
                                                Text(
                                                    getfffd(uI, pI).toString()),
                                                IconButton(
                                                    icon: Icon(Icons.add),
                                                    onPressed: () =>
                                                        setState(() {
                                                          _sql.changeValueFromIndex(
                                                              uI, pI, 1);
                                                        }))
                                              ],
                                            ),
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

  int getfffd(int uI, int pI) {
    return _sql.session[_fbUtil.users.users.keys.elementAt(uI)] == null
        ? 0
        : _sql.session[_fbUtil.users.users.keys.elementAt(uI)]
                [_fbUtil.prizes.prizes.keys.elementAt(pI)] ??
            0;
  }
}
