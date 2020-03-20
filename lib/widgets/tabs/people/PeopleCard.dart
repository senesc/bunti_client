import 'package:bunti_client/util/firebase/FirebaseSingleton.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

class PeopleCard extends StatefulWidget {
  @override
  _PeopleCardState createState() => _PeopleCardState();
}

class _PeopleCardState extends State<PeopleCard> {
  final FirebaseUtil _fbUtil = FirebaseUtil.getInstance();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _fbUtil.users.initComplete,
      builder: (context, initCompl) {
        if (initCompl.hasData) {
          return Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: StreamBuilder<Map<dynamic, dynamic>>(
                  stream: _fbUtil.users.onUserChange,
                  initialData: _fbUtil.users.users,
                  builder: (context, userList) {
                    return Container(
                      child: Column(
                        children: List<Widget>.generate(
                                userList.data.values.length, (i) {
                              return ListTile(
                                isThreeLine: true,
                                leading: userList.data.values
                                            .elementAt(i)['profile_pic_url'] ==
                                        null
                                    ? Icon(Icons.account_circle)
                                    : ClipOval(
                                        child: CachedNetworkImage(
                                        width: 48,
                                        height: 48,
                                        imageUrl: userList.data.values
                                            .elementAt(i)['profile_pic_url'],
                                      )),
                                title: Text(
                                    userList.data.values.elementAt(i)['name'] ??
                                        'err'),
                                trailing: Text(userList.data.values
                                        .elementAt(i)['score']
                                        .toString() ??
                                    'err'),
                                subtitle: Text(
                                    userList.data.values.elementAt(i)['nick'] ??
                                        'defau'),
                              );
                            }) ??
                            [Placeholder()],
                      ),
                    );
                  }));
        } else {
          return Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Text('Caricamento'),
                LinearProgressIndicator(),
              ],
            ),
          );
        }
      },
    );
  }
}
