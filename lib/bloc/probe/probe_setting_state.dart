part of 'probe_setting_bloc.dart';

// ignore: must_be_immutable
class ProbeSettingState extends Equatable {
  // การแจ้งเตือน
  final bool isNotification;
  // แจ้งอุณหภูมิกลับช่วงเข้า
  final bool temEntryNoti;
  // หน่วงการแจ้งเตือนครั้งแรก
  final int notiDelay;
  // แจ้งเตือนซ้ำ (ทุกกี่นาที)
  final int notiRepeat;
  // แจ้งเตือนทุกวัน หรือไม่?
  final bool isDairyNoti;
  // แจ้งเตือนที่วันที่ 1
  final String firstDay; 
  // เวลาเริ่มต้นช่วงที่ 1
  final TimeOfDay? firstTime;
  // แจ้งเตือนที่วันที่ 2
  final String secondDay;
  // เวลาเริ่มต้นช่วงที่ 2
  final TimeOfDay? secondTime;
  // แจ้งเตือนที่วันที่ 3
  final String thirdDay;
  // เวลาเริ่มต้นช่วงที่ 3
  final TimeOfDay? thirdTime;

  const ProbeSettingState({
    this.temEntryNoti = true, 
    this.isNotification = true,
    this.notiDelay = 0,
    this.notiRepeat = 0,
    this.isDairyNoti = true,
    this.firstDay = 'MON',
    this.firstTime,
    this.secondDay = 'TUE',
    this.secondTime,
    this.thirdDay = 'FRI',
    this.thirdTime
  });

  ProbeSettingState copyWith({bool? temEntryNoti, bool? isNotification, int? notiDelay, int? notiRepeat,bool? isDairyNoti,String? firstDay,TimeOfDay? firstTime,String? secondDay,TimeOfDay? secondTime,String? thirdDay,TimeOfDay? thirdTime}) {
    return ProbeSettingState(
      temEntryNoti: temEntryNoti ?? this.temEntryNoti, 
      isNotification: isNotification ?? this.isNotification,
      notiDelay: notiDelay ?? this.notiDelay,  
      notiRepeat: notiRepeat ?? this.notiRepeat,
      isDairyNoti: isDairyNoti ?? this.isDairyNoti,
      firstDay: firstDay ?? this.firstDay,
      firstTime: firstTime ?? this.firstTime,
      secondDay: secondDay ?? this.secondDay,
      secondTime: secondTime ?? this.secondTime,
      thirdDay: thirdDay ?? this.thirdDay,
      thirdTime: thirdTime ?? this.thirdTime
    );
  }

  @override
  List<Object> get props => [temEntryNoti, isNotification, notiDelay, notiRepeat, isDairyNoti, firstDay, ?firstTime, secondDay, ?secondTime, thirdDay, ?thirdTime];
}
