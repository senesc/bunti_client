import 'package:bunti_client/util/firebase/FirebaseSingleton.dart';
import 'package:flutter/material.dart';

class OverviewPage extends StatefulWidget {
  @override
  _OverviewPageState createState() => _OverviewPageState();
}

class _OverviewPageState extends State<OverviewPage>
    with SingleTickerProviderStateMixin {
  FirebaseUtil _fbUtil = FirebaseUtil.getInstance();

  List<List<int>> counters; //TODO initialize now for release

  @override
  void initState() {
    super.initState();
    _fbUtil.prizes.onPrizeChange.listen((prizes) {
      _fbUtil.users.initComplete.then((b) {
        counters = List.filled(
            _fbUtil.users.users.length, List.filled(prizes.length, 0));
      });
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
            onPressed: null,
            tooltip: 'Azzera tutto',
          )
        ],
        body: FutureBuilder(
            future: _fbUtil.users.initComplete,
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
                        child: StreamBuilder<List<Map<dynamic, dynamic>>>(
                            //TODO don't rebuild completely for each change but
                            stream: _fbUtil.prizes.onPrizeChange,
                            initialData: _fbUtil.prizes.prizes ?? List(),
                            builder: (context, prizeSn) {
                              counters ??= List.filled(
                                  //TODO implement here persistence
                                  _fbUtil.users.users.length,
                                  List.filled(_fbUtil.prizes.prizes.length, 0));
                              return TabBarView(
                                children: List<Widget>.generate(
                                    _fbUtil.users.users.length, (i) {
                                  return ListView(
                                      children: List<Widget>.generate(
                                          prizeSn.data.length, (j) {
                                    return ListTile(
                                      title: Text(
                                          prizeSn.data[j]['name'] ?? 'err'),
                                      subtitle: Text(
                                          prizeSn.data[j]['value'].toString() ??
                                              'err'),
                                      trailing: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        mainAxisAlignment:
                                            MainAxisAlignment.end,
                                        children: <Widget>[
                                          IconButton(
                                              icon: Icon(Icons.remove),
                                              onPressed: () => setState(() {
                                                    _changeCounter(i, j, -1);
                                                  })),
                                          Text(counters[i][j].toString()),
                                          IconButton(
                                              icon: Icon(Icons.add),
                                              onPressed: () => setState(() {
                                                    if (counters[i][j] + 1 >=
                                                        0) {
                                                      counters[i][j] += 1;
                                                    }
                                                  }))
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
                              );
                            }),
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
      counters[user][prize] += value;
    }
    //TODO save
  }
}
