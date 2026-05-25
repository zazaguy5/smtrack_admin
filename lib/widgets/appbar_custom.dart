import 'package:flutter/material.dart';
import 'package:smtrack_admin/const_value.dart';

class AppbarCustom extends StatelessWidget {
  final String title;
  const AppbarCustom({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 69,
      width: double.infinity,
      decoration: BoxDecoration(
        color: primaryColor,
        borderRadius: BorderRadius.only(bottomLeft: Radius.circular(15), bottomRight: Radius.circular(15)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: Icon(Icons.arrow_back_ios_rounded, color: Colors.white, size: 30)
              ),
              const SizedBox(width: 10),
              Text(title, style: TextStyle(fontSize: 22, color: Colors.white, fontWeight: FontWeight.bold)),
            ],
          ),
        ],
      ),
    );
  }
}