import 'package:flutter/material.dart';
import 'package:smtrack_admin/const_value.dart';

Widget checkboxCustom(String title, bool isCheck) {
  return Row(
    children: [
      const SizedBox(width: 10),
      Container(
        width: 22,
        height: 22,
        margin: const EdgeInsets.only(right: 10),
        decoration: BoxDecoration(
          border: isCheck? null : Border.all(color: Colors.black54, width: 3),
          borderRadius: BorderRadius.circular(20),
          color: isCheck? Color.fromRGBO(82, 113, 255, 1) : Colors.transparent,
        ),
        child: const Icon(Icons.check, color: Colors.white, size: 15),
      ),
      Text(title, style: TextStyle(color: Colors.black54, fontSize: 20, fontWeight: FontWeight.w500))
    ],
  );
}

InputDecoration decorationTxtField() {
  return InputDecoration(
    contentPadding: EdgeInsets.symmetric(horizontal: 8),
    enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: const Color.fromARGB(255, 66, 64, 68)), borderRadius: BorderRadius.circular(15)),
    errorBorder: OutlineInputBorder(borderSide: BorderSide(color: redColor), borderRadius: BorderRadius.circular(15)),
    focusedErrorBorder: OutlineInputBorder(borderSide: BorderSide(color: redColor), borderRadius: BorderRadius.circular(15)),
    focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: secColorDarkSub), borderRadius: BorderRadius.circular(15)),
    disabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Color.fromRGBO(212, 212, 212, 1)), borderRadius: BorderRadius.circular(15)),
  );
}