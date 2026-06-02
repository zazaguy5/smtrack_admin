import 'package:awesome_snackbar_content/awesome_snackbar_content.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smtrack_admin/const_value.dart';
import 'package:smtrack_admin/bloc/device/devices_bloc.dart';
import 'package:smtrack_admin/bloc/user/users_bloc.dart';
import 'package:smtrack_admin/utils/api.dart';
import 'package:smtrack_admin/utils/preference.dart';
import 'package:smtrack_admin/utils/snackbar.dart';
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
  final api = Api();
  final configStorage = ConfigStorage();

  void _showSettingsSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 36, height: 4,
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(99)),
              ),
              BlocBuilder<UsersBloc, UsersState>(
                builder: (context, state) {
                  return _sheetItem(context, icon: Icons.delete, title: 'ลบบัญชีผู้ใช้', iconColor: Colors.redAccent, titleColor: Colors.redAccent, 
                    onTap: () async {
                      showDialogConfirm(context, 'ลบบัญชี', 'ท่านต้องการลบบัญชีหรือไม่?', () async {
                        Navigator.pop(context);
                        loadingWidget(context);

                        // ลบบัญชีและกลับไปหน้าเข้าสู่ระบบ
                        try {
                          await api.deleteUser(state.id);
                          await configStorage.clearTokens();
                          if (context.mounted) {
                            context.read<DevicesBloc>().add(ClearDevices());
                            context.read<UsersBloc>().add(RemoveUser());
                            Navigator.of(context).pop();
                            Navigator.pushNamedAndRemoveUntil(context, custom_route.Route.login, (route) => false);
                          }
                        } on Exception catch (e) {
                          if (!context.mounted) return;
                          Navigator.pop(context);
                          if (kDebugMode) print(e.toString());
                          if (context.mounted) {
                            ShowSnackbar.snackbar(ContentType.failure, "ผิดพลาด", "ไม่สามารถลบบัญชีได้");
                          }
                        }
                      }, primaryColor, redColor);
                    },
                  );
                },
              ),
              _sheetItem(
                context,
                icon: Icons.privacy_tip_outlined,
                title: 'นโยบายความเป็นส่วนตัว',
                iconColor: primaryColor,
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(context, MaterialPageRoute(
                    builder: (_) => WebviewWidget(url: 'https://siamatic.co.th/privacy-policy', title: 'นโยบายความเป็นส่วนตัว'),
                  ));
                },
              ),
              _sheetItem(
                context,
                icon: Icons.info_outline_rounded,
                title: 'ข้อกำหนดและเงื่อนไข',
                iconColor: primaryColor,
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(context, MaterialPageRoute(
                    builder: (_) => WebviewWidget(url: 'https://siamatic.co.th/terms-conditions', title: 'ข้อกำหนดและเงื่อนไข'),
                  ));
                },
              ),
              const Divider(height: 8, indent: 16, endIndent: 16),
              _sheetItem(
                context,
                icon: Icons.logout_rounded,
                title: 'ออกจากระบบ',
                iconColor: Colors.redAccent,
                titleColor: Colors.redAccent,
                onTap: () {
                  Navigator.pop(context);
                  final configStorage = ConfigStorage();
                  showDialogConfirm(
                    context, 'ออกจากระบบ', 'ท่านต้องการออกจากระบบหรือไม่?',
                    () async {
                      loadingWidget(context);
                      await configStorage.clearTokens();
                      if (context.mounted) {
                        context.read<UsersBloc>().add(RemoveUser());
                        context.read<DevicesBloc>().add(ClearDevices());
                        Navigator.of(context).pop();
                        Navigator.pushNamedAndRemoveUntil(context, custom_route.Route.login, (route) => false);
                      }
                    },
                    primaryColor, const Color.fromARGB(255, 170, 168, 168),
                  );
                },
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sheetItem(BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color? iconColor,
    Color? titleColor,
  }) {
    return ListTile(
      onTap: onTap,
      leading: Container(
        width: 38, height: 38,
        decoration: BoxDecoration(
          color: (iconColor ?? primaryColor).withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: iconColor ?? primaryColor, size: 20),
      ),
      title: Text(
        title,
        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: titleColor ?? const Color(0xFF2C2C2C)),
      ),
      trailing: Icon(Icons.chevron_right_rounded, color: Colors.grey.shade400, size: 20),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FB),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // ── Header ──
            Container(
              width: screenSize.width,
              height: 64,
              color: primaryColor,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const TitleName(),
                  IconButton(
                    onPressed: () => _showSettingsSheet(context),
                    icon: const Icon(Icons.menu_rounded, color: Colors.white, size: 26),
                    padding: const EdgeInsets.only(right: 8),
                  ),
                ],
              ),
            ),

            // ── Content ──
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 10),
                    const SelectDropdown(),
                    const SizedBox(height: 10),
                    Text(
                      'รายการเครื่องทั้งหมด',
                      style: TextStyle(fontSize: 18, color: textColor1, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: screenSize.height * 0.5,
                      child: const DeviceLists(),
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