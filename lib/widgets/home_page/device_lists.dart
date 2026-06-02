import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smtrack_admin/const_value.dart';
import 'package:smtrack_admin/utils/route.dart' as custom_route;
import 'package:smtrack_admin/bloc/device/devices_bloc.dart';

class DeviceLists extends StatefulWidget {
  const DeviceLists({super.key});

  @override
  State<DeviceLists> createState() => _DeviceListsState();
}

class _DeviceListsState extends State<DeviceLists> {
  //Timer? _timer;
  late String ward;

  // @override
  // void initState() {
  //   super.initState();
  //   _timer = Timer.periodic(const Duration(seconds: 10), (timer) {
  //     context.read<DevicesBloc>().add(GetDevices(ward));
  //   });
  // }

  // @override
  // void dispose() {
  //   _timer!.cancel();
  //   super.dispose();
  // }

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: BlocBuilder<DevicesBloc, DevicesState>(
        builder: (context, state) {
          ward = state.wardId;
          return state.isLoading? Center(child: CircularProgressIndicator()) : state.devices.isEmpty? Center(child: Text('ไม่มีข้อมูล',style: TextStyle(fontSize: 26, fontWeight: FontWeight.w400, color: textColor1),)) : ListView.builder(
            padding: EdgeInsets.only(top: 0,bottom: 0),
            itemCount: state.devices.length,
            itemBuilder: (context, i) {
              return GestureDetector(
                onTap: () => Navigator.pushNamed(context, custom_route.Route.deviceDetail, arguments: {'device': state.devices[i].name!, 'serial': state.devices[i].serial!}),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.all(Radius.circular(15)),
                    boxShadow: [
                      BoxShadow(
                        color: Color.fromRGBO(181, 181, 181, 0.5), 
                        blurRadius: 2,
                        offset: Offset(2, 3)
                      ), 
                      BoxShadow(
                        color: Color.fromRGBO(181, 181, 181, 0.5), 
                        blurRadius: 2, 
                        offset: Offset(0, 0)
                      ),
                      BoxShadow(
                        color: Color.fromRGBO(181, 181, 181, 0.5), 
                        blurRadius: 2, 
                        offset: Offset(2, 2)
                      )
                    ],
                  ),
                  child: ListTile(
                    title: Row(
                      children: [
                        Text("ชื่อเครื่อง", style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: const Color.fromARGB(255, 109, 109, 109))),
                        const SizedBox(width: 5),
                        SizedBox(width: MediaQuery.of(context).size.width * 0.5, child: Text(state.devices[i].name ?? "", style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: const Color.fromARGB(221, 48, 48, 48)), maxLines: 1, overflow: TextOverflow.ellipsis)),
                      ],
                    ),
                    subtitle: Text("เลขซีเรียล ${state.devices[i].serial ?? "-"}" , style: TextStyle(fontWeight: FontWeight.w500, fontSize: 12, color: Colors.black54)),
                    trailing: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [ 
                        const SizedBox(height: 10),
                        Stack(
                          alignment: Alignment.center,
                          children: [
                            DecoratedBox(decoration: BoxDecoration(color: state.devices[i].online! ? Colors.green : Colors.red, borderRadius: BorderRadius.circular(12)), child: SizedBox(width: 55, height: 20)),
                            Text(state.devices[i].online! ? "online" : "offline", style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                          ],
                        ), 
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      )
    );
  }
}