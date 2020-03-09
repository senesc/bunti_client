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
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          return Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: StreamBuilder<List<Map<dynamic, dynamic>>>(
                  stream: _fbUtil.users.onUserUpdate,
                  initialData: _fbUtil.users.users,
                  builder: (context, userList) {
                    return Container(
                      child: Column(
                        children: userList.data.map<Widget>((u) {
                              return ListTile(
                                leading: u['profile_pic_url'] == null
                                    ? Icon(Icons.account_circle)
                                    : ClipOval(
                                        child: CachedNetworkImage(
                                        width: 48,
                                        height: 48,
                                        imageUrl: u['profile_pic_url'],
                                      )),
                                title: Text(u['name'] ?? 'err'),
                                trailing: Text(u['score'].toString() ?? 'err'),
                                subtitle: Text(u['nick'] ?? 'defau'),
                              );
                            })?.toList() ??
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
