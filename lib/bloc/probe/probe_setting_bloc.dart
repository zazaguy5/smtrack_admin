import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';

part 'probe_setting_event.dart';
part 'probe_setting_state.dart';

class ProbeSettingBloc extends Bloc<ProbeSettingEvent, ProbeSettingState> {
  ProbeSettingBloc() : super(ProbeSettingState()) {
    on<SetValues>((event, emit) {
      emit(state.copyWith(
          temEntryNoti: event.temEntryNoti ?? state.temEntryNoti,
          isNotification: event.isNotification ?? state.isNotification,
          notiDelay: event.notiDelay ?? state.notiDelay,
          notiRepeat: event.notiRepeat ?? state.notiRepeat,
          isDairyNoti: event.isDairyNoti ?? state.isDairyNoti,
          firstDay: event.firstDay ?? state.firstDay,
          secondDay: event.secondDay ?? state.secondDay,
          thirdDay: event.thirdDay ?? state.thirdDay,
          firstTime: event.firstTime ?? state.firstTime,
          secondTime: event.secondTime ?? state.secondTime,
          thirdTime: event.thirdTime ?? state.thirdTime,
        )
      );
    });
  }
}
