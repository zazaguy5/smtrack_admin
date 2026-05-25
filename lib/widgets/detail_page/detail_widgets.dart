import 'package:flutter/material.dart';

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
    enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: const Color.fromARGB(255, 66, 64, 68)), borderRadius: BorderRadius.circular(15)),
    focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: const Color.fromARGB(255, 143, 200, 247)), borderRadius: BorderRadius.circular(15)),
    disabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Color.fromRGBO(212, 212, 212, 1)), borderRadius: BorderRadius.circular(15)),
  );
}