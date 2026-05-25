import 'dart:async';

import 'package:awesome_snackbar_content/awesome_snackbar_content.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:smtrack_admin/const_value.dart';
import 'package:smtrack_admin/models/devices.dart';
import 'package:smtrack_admin/utils/api.dart';
import 'package:smtrack_admin/utils/mqtt.dart';
import 'package:smtrack_admin/utils/snackbar.dart';
import 'package:smtrack_admin/widgets/default_widget.dart';
import 'package:smtrack_admin/widgets/detail_page/detail_widgets.dart';
import 'package:smtrack_admin/widgets/setting_page/value_control.dart';

class AdjustValueWidget extends StatefulWidget {
  final String serial;
  final Probe probe;
  const AdjustValueWidget({super.key, required this.serial, required this.probe});

  @override
  State<AdjustValueWidget> createState() => _AdjustValueWidgetState();
}

class _AdjustValueWidgetState extends State<AdjustValueWidget> {
  final client = MqttService();
  final api = Api();
  bool? mqttConected;
  Timer? _timer;

  num tempAdj = 0;
  num humiAdj = 0;
  num temp = 0;
  num humi = 0;

  final formKey = GlobalKey<FormState>();
  TextEditingController tempMaxController = TextEditingController(text: "0");
  TextEditingController tempMinController = TextEditingController(text: "0");
  TextEditingController humiMaxController = TextEditingController(text: "0");
  TextEditingController humiMinController = TextEditingController(text: "0");

  void initMqTT() async {
    final p = widget.probe;
    final serial = widget.serial;
    // เชื่อมต่อ MQTT เครื่องเพื่อดึงอุณหภูมิเรียลไทม์และความชื้นเรียลไทม์มาบอกค่า Adjust
    final connected = await client.connect();
    if (connected) {
      client.subscribe("$serial/temp/real");
      client.subscribe("$serial/$p/temp/real");
      client.publish("$serial/temp", "on");
      client.publish("siamatic/${client.getDevice(serial)}/$serial/temp", "on");
      client.publish("siamatic/${client.getDevice(serial)}/$serial/$p/temp", "on");
      _timer = Timer.periodic(const Duration(seconds: 30), (timer) {
        client.publish("$serial/temp", "on");
        client.publish("siamatic/${client.getDevice(serial)}/$serial/temp", "on");
        client.publish("siamatic/${client.getDevice(serial)}/$serial/$p/temp", "on");
      });
    }

    setState(() => mqttConected = connected);
    client.messageStream.listen((event) {
      if (kDebugMode) print('MQTT temp $serial: ${event['temp']}');
      if (kDebugMode) print('MQTT humi $serial:${event['humi']}');
      setState(() {
        temp = event['temp'] ?? 0.0;
        humi = event['humi'] ?? 0.0;
      });
    });
  }

  @override
  void initState() {
    final p = widget.probe;
    tempMinController.text = p.tempMin.toString();
    tempMaxController.text = p.tempMax.toString();
    humiMinController.text = p.humiMin.toString();
    humiMaxController.text = p.humiMax.toString();
    tempAdj = p.tempAdj ?? tempAdj;
    humiAdj = p.humiAdj ?? humiAdj;
    initMqTT();
    super.initState();
  }

  @override
  void dispose() {
    _timer?.cancel();
    client.publish('${widget.serial}/temp', "off");
    client.publish('siamatic/${client.getDevice(widget.serial)}/${widget.serial}/temp', "off");
    client.publish("siamatic/${client.getDevice(widget.serial)}/${widget.serial}/${widget.probe}/temp", "off");
    client.unsubscribe("${widget.serial}/temp/real");
    client.unsubscribe("${widget.serial}/${widget.probe}/temp/real");
    client.disconnect();
    super.dispose();
  }
    
  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: Column(
        children: [
          const SizedBox(height: 10),
          titleWidget("Serial", widget.probe.sn != null? widget.probe.sn! : ""),
          const SizedBox(height: 15),
      
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Min Temp", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: textColor1)),
                  const SizedBox(height: 5),
                  SizedBox(
                    width: 150,
                    child: TextFormField(
                      controller: tempMinController,
                      validator: (value) {
                        if (value == null || value.isEmpty) return 'กรุณากรอกข้อมูล';
      
                        final n = int.tryParse(value);
                        if (n == null) return 'กรุณาใส่เฉพาะตัวเลข';
                        return null;
                      },
                      decoration: decorationTxtField(),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(height: 15),
                ],
              ),
      
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Max Temp", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: textColor1)),
                  const SizedBox(height: 5),
                  SizedBox(
                    width: 150,
                    child: TextFormField(
                      controller: tempMaxController,
                      validator: (value) {
                        if (value == null || value.isEmpty) return 'กรุณากรอกข้อมูล';
      
                        final n = int.tryParse(value);
                        if (n == null) return 'กรุณาใส่เฉพาะตัวเลข';
                        return null;
                      },
                      decoration: decorationTxtField(),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(height: 15),
                ],
              ),
            ],
          ),
      
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Min Humi", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: textColor1)),
                  const SizedBox(height: 5),
                  SizedBox(
                    width: 150,
                    child: TextFormField(
                      controller: humiMinController,
                      validator: (value) {
                        if (value == null || value.isEmpty) return 'กรุณากรอกข้อมูล';
      
                        final n = int.tryParse(value);
                        if (n == null) return 'กรุณาใส่เฉพาะตัวเลข';
                        if (n < 0) return 'ค่าน้อยเกินไป (ขั้นต่ำ 0)';
                        if (n > 100) return 'ค่ามากเกินไป (สูงสุด 100)';
                        return null;
                      },
                      decoration: decorationTxtField(),
                      keyboardType: TextInputType.numberWithOptions(signed: false, decimal: false),
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(3)
                      ]
                    ),
                  ),
                  const SizedBox(height: 15),
                ],
              ),
      
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Max Humi", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: textColor1)),
                  const SizedBox(height: 5),
                  SizedBox(
                    width: 150,
                    child: TextFormField(
                      controller: humiMaxController,
                      validator: (value) {
                        if (value == null || value.isEmpty) return 'กรุณากรอกข้อมูล';
      
                        final n = int.tryParse(value);
                        if (n == null) return 'กรุณาใส่เฉพาะตัวเลข';
                        if (n < 0) return 'ค่าน้อยเกินไป (ขั้นต่ำ 0)';
                        if (n > 100) return 'ค่ามากเกินไป (สูงสุด 100)';
                        return null;
                      },
                      decoration: decorationTxtField(),
                      keyboardType: TextInputType.numberWithOptions(signed: false, decimal: false),
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(3)
                      ]
                    ),
                  ),
                  const SizedBox(height: 15),
                ],
              ),
            ],
          ),
          const SizedBox(height: 15),
      
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Temp Adjust', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: textColor1)),
                  const SizedBox(height: 5),
                  ValueControl(value: tempAdj, isTemp: true, minus: () => setState(() => tempAdj -= 0.1), add: () => setState(() => tempAdj += 0.1)),
                ],
              ),
          
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Humi Adjust', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: textColor1)),
                  const SizedBox(height: 5),
                  ValueControl(value: humiAdj, isTemp: false, minus: () => setState(() => humiAdj -= 1), add: () => setState(() => humiAdj += 1)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),
      
          Column(
            crossAxisAlignment: mqttConected == null? CrossAxisAlignment.start : CrossAxisAlignment.center,
            children: mqttConected != null? [
              Container(
                padding: const EdgeInsets.all(15),
                width: double.infinity,
                height: 100,
                decoration: BoxDecoration(
                  color: Color.fromRGBO(242, 242, 242, 1),
                  border: Border.all(width: 2, color: Color.fromRGBO(180, 180, 180, 1)),
                  borderRadius: BorderRadius.circular(18)
                ),
                child: Stack(
                  children: [
                    Positioned(left: 0, top: 0, child: Text('Real Temp', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: textColor1))),
                    Positioned(left: 0, bottom: 0, child: Text('${temp.toStringAsFixed(2)}°', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: textColor1))),
                    Positioned(right: 0, top: 0, child: Text('Adjusted Temp', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: textColor1))),
                    Positioned(right: 0, bottom: 0, child: Text('${(double.parse(tempAdj.toString()) + temp).toStringAsFixed(2)}°', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: textColor1))),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(15),
                width: double.infinity,
                height: 100,
                decoration: BoxDecoration(
                  color: Color.fromRGBO(242, 242, 242, 1),
                  border: Border.all(width: 2, color: Color.fromRGBO(180, 180, 180, 1)),
                  borderRadius: BorderRadius.circular(18)
                ),
                child: Stack(
                  children: [
                    Positioned(left: 0, top: 0, child: Text('Real Humi', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: textColor1))),
                    Positioned(left: 0, bottom: 0, child: Text('${humi.toStringAsFixed(2)}%', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: textColor1))),
                    Positioned(right: 0, top: 0, child: Text('Adjusted Humi', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: textColor1))),
                    Positioned(right: 0, bottom: 0, child: Text('${(int.parse(humiAdj.toString()) + humi).toStringAsFixed(2)}%', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: textColor1))),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ] : [Padding(
              padding: const EdgeInsets.all(20.0),
              child: CircularProgressIndicator(),
            )],
          ),
      
          InkWell(
            onTap: () async {
              loadingWidget(context);
      
              if (formKey.currentState!.validate()) {
                print('Temp Adjusted: $tempAdj');
                print('Temp Max: ${tempMaxController.text}');
                print('Temp Min: ${tempMinController.text}');
                print('Humi Adjusted: $humiAdj');
                print('Humi Max: ${humiMaxController.text}');
                print('Humi Min: ${humiMinController.text}');
                
                final payload = Probe(
                  tempAdj: tempAdj,
                  tempMin: num.tryParse(tempMinController.text),
                  tempMax: num.tryParse(tempMaxController.text),
                  humiAdj: humiAdj,
                  humiMin: num.tryParse(humiMinController.text),
                  humiMax: num.tryParse(humiMaxController.text)
                );
                try {
                  final result = await api.updateTempProbe(widget.probe.id!, payload);
                  if (result) {
                    if (context.mounted) {
                      Navigator.pop(context);
                      ShowSnackbar.snackbar(ContentType.success, "บันทึกข้อมูลสำเร็จ", "บันทึกข้อมูลสำเร็จ");
                    }
                  }
                } on Exception catch (e) {
                  if (kDebugMode) print(e);
                  if (context.mounted) {
                    Navigator.pop(context);
                    ShowSnackbar.snackbar(ContentType.failure, "เกิดข้อผิดพลาด", "ไม่สามารถบันทึกข้อมูลได้");
                  }
                }
              }
            },
            child: Container(
              width: double.infinity,
              height: 50,
              decoration: BoxDecoration(color: Color.fromRGBO(0, 191, 99, 1), borderRadius: BorderRadius.circular(15)),
              child: Center(child: Text("บันทึก", style: TextStyle(fontSize: 26, color: Colors.white, fontWeight: FontWeight.bold))),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}