import 'dart:io';

import 'package:flutter/material.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:smtrack_admin/bloc/device/devices_bloc.dart';
import 'package:smtrack_admin/bloc/probe/probe_setting_bloc.dart';
import 'package:smtrack_admin/bloc/user/users_bloc.dart';
import 'package:smtrack_admin/utils/network.dart';
import 'package:smtrack_admin/utils/preference.dart';
import 'package:smtrack_admin/utils/route.dart' as custom_route;
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter/services.dart';

void main() async {
  WidgetsBinding widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  // จัดการเกี่ยวกับหน้า Splash Screen (หน้าโหลดก่อนเข้าแอป)
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);
  List<ConnectivityResult> connectivityResult = await Connectivity().checkConnectivity();
  String route = "/";
  if (connectivityResult.contains(ConnectivityResult.none)) {
    route = "/error";
  } else {
    HttpOverrides.global = PostHttpOverrides();
    final configStorage = ConfigStorage();
    String? token = await configStorage.getAccessToken();
    if (token == null) {
      await configStorage.clearTokens();
      route = "/login";
    }
  }

  // ปรับให้แอปเป็นแนวตั้งเท่านั้น
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown
  ]);

  // ดึง Bloc ทั้งหมดมา
  // Bloc ตัวตั้งค่าโพรบ
  final devicesBloc = BlocProvider<DevicesBloc>(create: (context) => DevicesBloc());
  final userBloc = BlocProvider<UsersBloc>(create: (context) => UsersBloc());
  final probeSettingBloc = BlocProvider<ProbeSettingBloc>(create: (context) => ProbeSettingBloc());

  FlutterNativeSplash.remove();
  runApp(
    MultiBlocProvider(
      providers: [devicesBloc, userBloc, probeSettingBloc],
      child: App(path: route),
    ),
  );
}

class App extends StatelessWidget {
  final String path;
  const App({super.key, required this.path});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: custom_route.Route.navigatorKey,
      scaffoldMessengerKey: custom_route.Route.scaffoldMessengerKey,
      initialRoute: path,
      routes: custom_route.Route.getAll(),
      // ไม่ให้แสดง banner debug สีแดง
      debugShowCheckedModeBanner: false,
      // ปรับให้แอปรองรับภาษาไทย
      locale: const Locale('th', 'TH'),
      theme: ThemeData(
        scaffoldBackgroundColor: Colors.white,
        fontFamily: 'Kanit',
        canvasColor: Colors.white
      ),
      supportedLocales: const [Locale('th', 'TH'), Locale('en', 'EN')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      // ปรับให้การเลือกเวลาเป็น format 24 ชม.
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
          child: child!, 
        );
      },
    );
  }
}