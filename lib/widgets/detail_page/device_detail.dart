import 'package:flutter/material.dart';
import 'package:smtrack_admin/widgets/default_widget.dart';

class DeviceDetail extends StatelessWidget {
  final String device;
  final String serial;
  const DeviceDetail({super.key, required this.device, required this.serial});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 15),
        titleWidget("ชื่ออุปกรณ์", device),
        const SizedBox(height: 15),
        titleWidget("เลขซีเรียล", serial),
      ], 
    );
  }
}