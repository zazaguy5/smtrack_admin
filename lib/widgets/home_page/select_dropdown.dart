import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smtrack_admin/bloc/device/devices_bloc.dart';
import 'package:smtrack_admin/bloc/user/users_bloc.dart';
import 'package:smtrack_admin/models/hospitals.dart';
import 'package:smtrack_admin/widgets/search_dropdown.dart';

class SelectDropdown extends StatefulWidget {
  const SelectDropdown({super.key});

  @override
  State<SelectDropdown> createState() => _SelectDropdownState();
}

class _SelectDropdownState extends State<SelectDropdown> {
  List<Ward> wards = [];
  String? selectedhospitalId;
  String? selectedWardId;

  @override
  void initState() {
    super.initState();
    context.read<UsersBloc>().add(SetHospital());
  }

  // ดึงข้อมูลอุปกรณ์โรงพยาบาลและแผนก
  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    return BlocBuilder<UsersBloc, UsersState>(
      builder: (context, state) {
        if(state.isLoading) {
          return SizedBox(height: 150, width: screenSize.width, child: Center(child: CircularProgressIndicator()));
        }
        if(state.hospital.isEmpty) {
          return SizedBox(height: 150, width: screenSize.width, child: Center(child: Text('ไม่มีข้อมูล',style: TextStyle(fontSize: 30, fontWeight: FontWeight.w600, color: Colors.black),)),);
        }
        if(wards.isEmpty) {
          wards = state.hospital.first.ward!;
          Ward? ward = wards.firstWhere((u) => u.id == wards.first.id!);
          selectedhospitalId = state.hospital.first.id;
          selectedWardId = wards.first.id;
          context.read<DevicesBloc>().add(SetHospitalData(state.hospital.first.id!, state.hospital.first.ward!.first.id!, ward.type!));
          context.read<DevicesBloc>().add(GetDevices(state.hospital.first.ward!.first.id!));
        }
        List<Widget> widget = [
          CustomSearchDropdown<HospitalData>(
            items: state.hospital,
            selectedItem: state.hospital.firstWhere((h) => h.id == selectedhospitalId),
            labelText: 'โรงพยาบาล',
            width: screenSize.width * 0.95,
            menuHeight: screenSize.height * 0.6,
            backgroundColor: Colors.white,
            textColor: Colors.black,
            textStyle: TextStyle(fontSize: 14, color: Colors.black),
            labelStyle: TextStyle(fontSize: 14, color: Colors.black),
            getDisplayText: (hospital) => hospital!.hosName ?? '',
            getValue: (hospital) => hospital.id ?? '',
            onChanged: (hospital) {
              Iterable<Ward> ward = hospital!.ward!;
              // อัปเดต local state
              wards = ward.toList();
              selectedhospitalId = hospital.id;
              selectedWardId = hospital.ward!.first.id!;

              if (ward.isNotEmpty) {
                context.read<UsersBloc>().add(SetLoading(true));
                final wardVal = hospital.ward!.first.id!;
                final wardValType = hospital.ward!.first.type!;
                
                // อัปเดต state ก่อน
                context.read<DevicesBloc>().add(SetHospitalData(hospital.id!, wardVal, wardValType));
                context.read<DevicesBloc>().add(GetDevices(wardVal));
                context.read<UsersBloc>().add(SetLoading(false));
              }
              setState(() {});
            },
          ),
          CustomSearchDropdown<Ward>(
            items: wards.where((w) => w.type == "NEW").toList(),
            selectedItem: wards.firstWhere((w) => w.id == selectedWardId),
            labelText: 'วอร์ด',
            width: screenSize.width * 0.95,
            menuHeight: screenSize.height * 0.6,
            backgroundColor: Colors.white,
            textColor: Colors.black,
            textStyle: TextStyle(fontSize: 14, color: Colors.black),
            labelStyle: TextStyle(fontSize: 14, color: Colors.black),
            getDisplayText: (ward) => ward!.wardName ?? '',
            getValue: (ward) => ward.id ?? '',
            onChanged: (ward) {
              if (ward != null) {
                context.read<UsersBloc>().add(SetLoading(true));
                final selectedHospitalId = state.hospitalSelected;
                context.read<DevicesBloc>().add(SetHospitalData(selectedHospitalId, ward.id!, ward.type!));
                context.read<DevicesBloc>().add(GetDevices(ward.id!));
                context.read<UsersBloc>().add(SetLoading(false));
                
                setState(() {
                  selectedWardId = ward.id;
                });
              }
            },
          ),
        ];
        return Center(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: widget,
          ),
        );
      },
    );
  }
}