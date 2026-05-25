import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smtrack_admin/const_value.dart';
import 'package:smtrack_admin/bloc/device/devices_bloc.dart';
import 'package:smtrack_admin/bloc/user/users_bloc.dart';
import 'package:smtrack_admin/utils/preference.dart';
import 'package:smtrack_admin/widgets/default_widget.dart';
import 'package:smtrack_admin/widgets/home_page/device_lists.dart';
import 'package:smtrack_admin/widgets/home_page/select_dropdown.dart';
import 'package:smtrack_admin/utils/route.dart' as custom_route;
import 'package:smtrack_admin/widgets/title.dart';
import 'package:smtrack_admin/widgets/webview_widget.dart';

class HomePage extends StatefulWidget {    
  const HomePage({super.key, this.selectedItem});
  final CustomPopupMenuItem? selectedItem;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late CustomPopupMenuItem? _selectedItem;

  @override
  void initState() {
    super.initState();
    _selectedItem = widget.selectedItem;
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    return Scaffold(
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: screenSize.width,
              height: 90,
              decoration: BoxDecoration(borderRadius: BorderRadius.only(bottomLeft: Radius.circular(10), bottomRight: Radius.circular(10)), color: primaryColor),
              child: SafeArea(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [ TitleName(), BlocBuilder<UsersBloc, UsersState>(
                    builder: (context, state) {
                      return PopupMenuButton<CustomPopupMenuItem>(
                        initialValue: _selectedItem,
                        color: Colors.white,
                        constraints: BoxConstraints.tightFor(width: 220, height: 200),
                        itemBuilder: (BuildContext context) {
                          return <PopupMenuEntry<CustomPopupMenuItem>>[
                            CustomCustomPopupMenuItem(
                              value: CustomPopupMenuItem( 
                                title: 'นโยบายความเป็นส่วนตัว',
                                icon: Icons.privacy_tip,
                                onTap: () {
                                  Navigator.pop(context);
                                  Navigator.push(context, MaterialPageRoute(builder: (context) => WebviewWidget(url: 'https://siamatic.co.th/privacy-policy', title: 'นโยบายความเป็นส่วนตัว'),));
                                },
                              ),
                            ),
                            CustomCustomPopupMenuItem(
                              value: CustomPopupMenuItem(
                                title: 'ข้อกำหนดและเงื่อนไข',
                                icon: Icons.info,
                                onTap: () {
                                  Navigator.pop(context);
                                  Navigator.push(context, MaterialPageRoute(builder: (context) => WebviewWidget(url: 'https://siamatic.co.th/terms-conditions', title: 'ข้อกำหนดและเงื่อนไข'),));
                                },
                              ),
                            ),
                            CustomCustomPopupMenuItem(
                              value: CustomPopupMenuItem(
                                title: 'ออกจากระบบ',
                                icon: Icons.logout,
                                onTap: () {
                                  final configStorage = ConfigStorage();
                      
                                  showDialogConfirm(context, 'ออกจากระบบ', 'ท่านต้องการออกจากระบบหรือไม่?', () async {
                                    loadingWidget(context);
                              
                                    // ออกจากระบบไปหน้าเข้าสู่ระบบ
                                    await configStorage.clearTokens();
                                    if (context.mounted) {
                                      context.read<UsersBloc>().add(RemoveUser());
                                      context.read<DevicesBloc>().add(ClearDevices());
                                      Navigator.of(context).pop();
                                      Navigator.pushNamedAndRemoveUntil(context, custom_route.Route.login, (route) => false);
                                    } 
                                    }, Colors.red, Colors.blue
                                  );
                                }
                              ),
                            ),
                          ];
                        },
                        child: Padding(
                          padding: const EdgeInsets.only(right: 8.0),
                          child: Icon(Icons.settings, color: Colors.white, size: 30),
                        ),
                      );
                    },
                  )],
                ),
              ),
            ),
            //AppbarCustom(title: "หน้าหลัก", action: true),

            Padding(
              padding: const EdgeInsetsGeometry.symmetric(horizontal: 10), 
              child: SingleChildScrollView(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SelectDropdown(),
                    const SizedBox(height: 10),
                    Text("รายการเครื่องทั้งหมด", style: TextStyle(fontSize: 18, color: textColor1, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 10),

                    SizedBox(
                      height: MediaQuery.of(context).size.height * 0.5,
                      child: const DeviceLists()
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// คลาส CustomPopupMenuItem สำหรับสร้างเมนูแบบป็อปอัพ
class CustomPopupMenuItem {
  final String title;
  final IconData icon;
  final Function() onTap;

  CustomPopupMenuItem({
    required this.title,
    required this.icon,
    required this.onTap,
  });
}

// คลาส CustomCustomPopupMenuItem สำหรับแปลง CustomPopupMenuItem ให้เป็น PopupMenuEntry
class CustomCustomPopupMenuItem extends PopupMenuEntry<CustomPopupMenuItem> {
  final CustomPopupMenuItem value;

  const CustomCustomPopupMenuItem({super.key, required this.value});

  @override
  double get height => kMinInteractiveDimension;

  @override
  bool represents(CustomPopupMenuItem? value) => this.value == value;

  @override
  State createState() => _CustomCustomPopupMenuItemState();
}

class _CustomCustomPopupMenuItemState extends State<CustomCustomPopupMenuItem> {
  @override
  Widget build(BuildContext context) {
    return TextButton.icon(onPressed: widget.value.onTap, style: TextButton.styleFrom(alignment: Alignment.centerLeft,padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 10)), icon: Icon(widget.value.icon, size: 20, color: primaryColor), label: Text(widget.value.title, style: TextStyle(color: primaryColor, fontSize: 16)));
  }
}