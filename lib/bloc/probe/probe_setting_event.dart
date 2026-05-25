part of 'probe_setting_bloc.dart';

sealed class ProbeSettingEvent extends Equatable {
  const ProbeSettingEvent();

  @override
  List<Object?> get props => [];
}

class SetValues extends ProbeSettingEvent {
  final bool? temEntryNoti;
  final bool? isNotification;
  final int? notiDelay;
  final int? notiRepeat;
  final bool? isDairyNoti;
  final String? firstDay;
  final TimeOfDay? firstTime;
  final String? secondDay;
  final TimeOfDay?  secondTime;
  final String?  thirdDay;
  final TimeOfDay?  thirdTime;
  
  const SetValues({this.temEntryNoti,this.isNotification,this.notiDelay,this.notiRepeat,this.isDairyNoti,this.firstDay,this.firstTime,this.secondDay,this.secondTime,this.thirdDay,this.thirdTime});

  @override
  List<Object?> get props => [temEntryNoti,isNotification,notiDelay,notiRepeat,isDairyNoti,firstDay,firstTime,secondDay,secondTime,thirdDay,thirdTime];
}