import 'package:flutter/material.dart';

final List<String> weekDays = ['จันทร์', 'อังคาร', 'พุธ', 'พฤหัส', 'ศุกร์'];
const String BASE_URL = "https://tms.siamatic.co.th/smtrack";
const String DEFAULT_PIC = "https://drive.siamatic.co.th/media/image/default-pic.png";

const primaryColor = Color.fromRGBO(67, 91, 178, 1);
const secondaryColor = Color.fromRGBO(0, 191, 99, 1);
const textColor1 = Color.fromRGBO(84, 84, 84, 1);
const boxColorDark = Color.fromARGB(255, 124, 124, 124);
const secColorDarkSub = Color.fromARGB(255, 133, 177, 255);
const orangeColor = Color.fromRGBO(248, 194, 129, 1);
const redColor = Color.fromRGBO(238, 110, 87, 1);// ignore_for_file: constant_identifier_names
class TimerContants {
  static const Duration CONNECT_TIMEOUT = Duration(seconds: 20);
  static const Duration RECEIVE_TIMEOUT = Duration(seconds: 10);
  static const List<String> day = ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN', 'OFF'];
  static const List<String> timeList = ['0', '5', '10', '15', '20', '25', '30'];
  static List<String> minute = List.generate(6, (index) => '${index}0');
  static List<String> hour = List.generate(24, (index) => '${index <= 9 ? '0' : ''}$index');
}