import 'package:bunti_client/util/firebase/FirebaseSingleton.dart';
import 'package:bunti_client/widgets/SessionSheet.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

class OverviewPage extends StatefulWidget {
  @override
  _OverviewPageState createState() => _OverviewPageState();
}

class _OverviewPageState extends State<OverviewPage>
    with SingleTickerProviderStateMixin {
  FirebaseUtil _fbUtil = FirebaseUtil.getInstance();

  Future<List<bool>> allInits;
  List<List<int>> counters;

  List<Tab> _tabs;

  @override
  void initState() {
    super.initState();
    allInits =
        Future.wait([_fbUtil.users.initComplete, _fbUtil.prizes.initComplete]);
    _fbUtil.users.initComplete.then((_) async {
      await _fbUtil.prizes.initComplete;
      counters = List(_fbUtil.users.users.length);
      counters.fillRange(
          0,
          counters.length,
          List(_fbUtil.prizes.prizes.length)
            ..fillRange(0, _fbUtil.prizes.prizes.length, 0));
      //_tabViews = List<Widget>.generate(length, generator)
    });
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
          )
        ],
        body: FutureBuilder(
            future: allInits,
            builder: (context, initCompl) {
              if (initCompl.hasData) {
                return DefaultTabController(
                  length: _fbUtil.users.users.length,
                  child: Column(
                    children: <Widget>[
                      TabBar(
                        labelColor: Colors.black,
                        indicatorPadding: EdgeInsets.symmetric(horizontal: 35),
                        tabs: List<Tab>.generate(_fbUtil.users.users.length,
                            (i) => Tab(text: _fbUtil.users.users[i]['nick'])),
                        unselectedLabelColor: Colors.grey.shade500,
                      ),
                      Expanded(
                        child: TabBarView(
                          children: List<Widget>.generate(
                              _fbUtil.users.users.length, (i) {
                            return ListView(
                                children: List<Widget>.generate(
                                    _fbUtil.prizes.prizes.length, (j) {
                              return ListTile(
                                title: Text(
                                    _fbUtil.prizes.prizes[j]['name'] ?? 'err'),
                                subtitle: Text(_fbUtil.prizes.prizes[j]['value']
                                        .toString() ??
                                    'err'),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: <Widget>[
                                    IconButton(
                                        icon: Icon(Icons.remove),
                                        onPressed: () =>
                                            _changeCounter(i, j, -1)),
                                    Text(counters[i][j].toString()),
                                    IconButton(
                                        icon: Icon(Icons.add),
                                        onPressed: () =>
                                            _changeCounter(i, j, 1))
                                  ],
                                ),
                              );
                            })
                                /*
                                children: List<Widget>.generate(
                                    _fbUtil.prizes.prizes.length, (j) {
                              return ListTile(
                                title: Text(
                                    _fbUtil.prizes.prizes[j]['name'] ?? 'err'),
                                subtitle: Text(_fbUtil.prizes.prizes[j]['value']
                                        .toString() ??
                                    'err'),
                                trailing: Row(
                                  children: <Widget>[
                                    IconButton(
                                        icon: Icon(Icons.remove),
                                        onPressed: () => _changeCounter(i, j,
                                            _fbUtil.prizes.prizes[j]['value'])),
                                    Text(counters[i][j].toString())
                                  ],
                                ),
                              );
                            })*/
                                );
                          }),
                        ),
                      ),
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

  void _changeCounter(int user, int prize, int value) {
    if (counters[user][prize] + value >= 0) {
      setState(() {
        counters[user][prize] += value;
      });
    }
    //TODO save
  }
}
