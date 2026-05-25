import 'package:awesome_snackbar_content/awesome_snackbar_content.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smtrack_admin/utils/route.dart' as custom_route;
import 'package:smtrack_admin/bloc/user/users_bloc.dart';
import 'package:smtrack_admin/utils/preference.dart';
import 'package:smtrack_admin/utils/snackbar.dart';
import 'package:smtrack_admin/widgets/default_widget.dart';

class TitleName extends StatefulWidget {
  const TitleName({super.key});

  @override
  State<TitleName> createState() => _TitleNameState();
}

class _TitleNameState extends State<TitleName> {
  final configStorage = ConfigStorage();

  @override
  void initState() {
    super.initState();
    context.read<UsersBloc>().add(SetUser());
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<UsersBloc, UsersState>(
      builder: (context, snapshot) {
        if (snapshot.error) {
          ShowSnackbar.snackbar(ContentType.success, "เกิดข้อผิดพลาดในการเชื่อมต่อ", "กรุณาล๊อคอินใหม่อีกครั้ง");
          configStorage.clearTokens();
          custom_route.Route.navigatorKey.currentState?.pushNamedAndRemoveUntil('/login', (route) => false);
        }
        if (snapshot.username != "") {
          return Row(
            children: [
              Center(
                child: Container(
                  padding: const EdgeInsets.all(2),
                  margin: const EdgeInsets.only(left: 10, right: 10), // Border width
                  decoration: BoxDecoration(color: Colors.white60, borderRadius: BorderRadius.circular(10)),
                  child: circleImageButton(snapshot.pic, 18, 50, () {}, 10),
                ),
              ),
              SizedBox(
                width: MediaQuery.of(context).size.width * 0.5,
                child: Text(snapshot.display, style: TextStyle(fontWeight: FontWeight.w900, fontSize: 22, color: Colors.white), overflow: TextOverflow.ellipsis),
              ),
            ],
          );
        } else {
          return Text('ไม่มีข้อมูล');
        }
      },
    );
  }
}
