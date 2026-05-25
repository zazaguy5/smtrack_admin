import 'package:smtrack_admin/pages/detail_page.dart';
import 'package:smtrack_admin/pages/home_page.dart';
import 'package:smtrack_admin/pages/login_page.dart';
import 'package:flutter/material.dart';

class Route {
  static final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
  static final GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();
  static const home = '/';
  static const login = '/login';
  static const deviceDetail = '/deviceDetail';

  static Map<String, WidgetBuilder> getAll() => _route;

  static final Map<String, WidgetBuilder> _route = {
    home: (context) => const HomePage(),
    login: (context) => const LoginPage(),
    deviceDetail: (context) => const DeviceDetailPage()
  };
}
