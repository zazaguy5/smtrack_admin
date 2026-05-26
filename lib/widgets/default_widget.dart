import 'package:cached_network_image/cached_network_image.dart';
import 'package:smtrack_admin/const_value.dart';
import 'package:flutter/material.dart';

Widget buildOption(String title, bool isPressed, BuildContext context, GestureTapCallback onTap) {
  final screenWidth = MediaQuery.of(context).size.width;
  return InkWell(
    onTap: onTap,
    child: AnimatedContainer(
      duration: Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      width: screenWidth * 0.45,
      height: 50,
      decoration: BoxDecoration(
        color: isPressed ? textColor1 : Color.fromRGBO(166, 166, 166, 1),
        borderRadius: BorderRadius.circular(20)
      ),
      child: Center(child: Text(title, style: TextStyle(color: Colors.white, fontWeight: FontWeight.w400, fontSize: 22))),
    ),
  );
}

Widget titleWidget(String title, String txt) {
  return Row(
    mainAxisAlignment: MainAxisAlignment.start,
    children: [
      Text(title, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: textColor1)),
      const SizedBox(width: 15),
      Flexible(
        child: Text(txt, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: textColor1), maxLines: 2, overflow: TextOverflow.ellipsis)
      )
    ],
  );
}

// UI โหลดข้อมูล
Future loadingWidget(BuildContext context) {
  return showDialog(
    context: context,
    barrierDismissible: false,
    barrierColor: Colors.black.withValues(alpha: 0.5), // พื้นหลังโปร่งใส
    builder: (context) {
      return Center(
        child: Container(
          width: 120,
          height: 120,
          decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(16)),
          padding: const EdgeInsets.all(20),
          child: const CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(Colors.white), strokeWidth: 6.0),
        ),
      );
    },
  );
}

// แสดง Dialog ถามผู้ใช้มีตอบ ใช่หรือไม่
Future showDialogConfirm(BuildContext context, String title, String? content, Function onConfirm, Color buttonColor, Color bnColortwo) async {
  return showDialog(
    context: context,
    barrierDismissible: false, // ไม่ให้ปิด Dialog โดยการคลิกนอก Dialog
    builder: (context) {
      return Center(
        child: Container(
          height: 230,
          width: 300,
          padding: EdgeInsets.all(20),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold, color: textColor1, decoration: TextDecoration.none)),
              const SizedBox(height: 30),
              Text(content!, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: const Color.fromARGB(255, 170, 168, 168),decoration: TextDecoration.none)),
              Spacer(),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton(
                    style: ButtonStyle(backgroundColor: WidgetStateProperty.all<Color>(bnColortwo), shape: WidgetStateProperty.all<RoundedRectangleBorder>(RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.0)))),
                    onPressed: () => onConfirm(),
                    child: Text('ตกลง', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white)),
                  ),
                  const SizedBox(width: 20),
                  OutlinedButton(
                    style: ButtonStyle(
                      backgroundColor: WidgetStateProperty.all<Color>(Colors.white),
                      shape: WidgetStateProperty.all<RoundedRectangleBorder>(RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.0), side: BorderSide(color: Colors.white, width: 1))),
                      side: WidgetStateProperty.all<BorderSide>(BorderSide(color: buttonColor)),
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text('ยกเลิก', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: buttonColor)),
                  ),
                ],
              ),
            ],
          ),
        )
      );
    },
  );
}

// รูปโปรไฟล์ วงกลมมีรูปภาพอยู่ด้านใน
Widget circleImageButton(String picPath, double size, double picHeight, GestureTapCallback onTap, double radius,) {
  return GestureDetector(
    onTap: onTap,
    child: ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox.fromSize(
        size: Size.fromRadius(size),
        child: CachedNetworkImage(
          imageUrl: picPath,
          placeholder: (context, url) => const CircularProgressIndicator(color: Colors.white70),
          errorWidget: (context, url, error) => const Icon(Icons.error),
          fit: BoxFit.fill,
          height: 50,
          scale: 0.7,
        ),
      ),
    ),
  );
}

// สวิทซ์เลื่อนสร้างขึ้นเอง
class CustomSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;
  final Color activeColor;
  final Color inactiveColor;
  final Color? thumbColor;
  final double width;
  final double height;

  const CustomSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.activeColor = Colors.deepOrange,
    this.inactiveColor = Colors.grey,
    this.thumbColor = Colors.white,
    this.width = 60,
    this.height = 30,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: Duration(milliseconds: 250),
        width: width,
        height: height,
        padding: EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(30), color: value ? activeColor : inactiveColor),
        child: Stack(
          children: [
            AnimatedAlign(
              duration: Duration(milliseconds: 250),
              alignment: value ? Alignment.centerRight : Alignment.centerLeft,
              child: Container(
                width: height - 6,
                height: height - 6,
                decoration: BoxDecoration(shape: BoxShape.circle, color: thumbColor, boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 2))]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Widget normalTextFormField({required String hintText, required TextEditingController controller, required TextInputType keyboardType, required FocusNode focus, required Color hintColor}) {
  return TextFormField(
    style: TextStyle(color: Colors.black),
    focusNode: focus,
    controller: controller,
    keyboardType: keyboardType,
    decoration: InputDecoration(
      hintText: hintText,
      hintStyle: TextStyle(color: hintColor),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide(color: orangeColor)),
    ),
  );
}