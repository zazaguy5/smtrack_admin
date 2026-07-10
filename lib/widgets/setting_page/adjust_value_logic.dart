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
import 'package:smtrack_admin/widgets/setting_page/adjust_value_widget.dart';
import 'package:smtrack_admin/widgets/setting_page/slider_dialog_control.dart';

class AdjustValueWidget extends StatefulWidget {
  final String serial;
  final Probe probe;
  const AdjustValueWidget({super.key, required this.serial, required this.probe});

  @override
  State<AdjustValueWidget> createState() => _AdjustValueWidgetState();
}

class _AdjustValueWidgetState extends State<AdjustValueWidget> {
  final client = MqttService();
  final api = Api.instance;
  bool? mqttConected;
  Timer? _timer;
  String mqttTopic = "";
  Timer? _timeout;

  // ค่า Adjust ครั้งที่แล้ว
  num tempAdj = 0, humiAdj = 0,
  // อุณหภูมิ Real Time 
  temp = 0, humi = 0,
  // ค่าเก่าก่อนปรับ adjust
  tempOld = 0, humiOld = 0;
  // ค่า Adjust ล่าสุด
  double tempAdjust = 0, humiAdjust = 0;
  bool isTempAdj = false, isHumiAdj = false;
  double tempDeviceMax = 120, tempDeviceMin = -40;
  double humiDeviceMax = 100, humiDeviceMin = 0;

  final formKey = GlobalKey<FormState>();
  final tempMaxController = TextEditingController(text: "0");
  final tempMinController = TextEditingController(text: "0");
  final humiMaxController = TextEditingController(text: "0");
  final humiMinController = TextEditingController(text: "0");

  void initMqTT() async {
    final p = widget.probe;
    final serial = widget.serial;
    await client.connect().then((connected) {
      if (connected) {
        mqttTopic = 'siamatic/${client.getDevice(serial)}/$serial';
        client.subscribe("$serial/temp/real");
        client.subscribe("$serial/${p.channel}/temp/real");

        client.publish("$serial/temp", "on");
        client.publish("$mqttTopic/", "on");
        client.publish("$mqttTopic/${p.channel}/temp", "on");

        _timer = Timer.periodic(const Duration(seconds: 30), (_) {
          client.publish("$serial/temp", "on");
          client.publish("$mqttTopic/temp", "on");
          client.publish("$mqttTopic/${p.channel}/temp", "on");
        });
      }

      if (!connected) {
        if (mounted) setState(() => mqttConected = false);
        return;
      }
    });

    _timeout = Timer(const Duration(minutes: 1), () {
      if (mounted && mqttConected == null) {
        setState(() => mqttConected = false);
      }
    });

    client.messageStream.listen((event) {
      if (kDebugMode) print('MQTT temp $serial: ${event['temp']} humi: ${event['humi']}');
      _timeout?.cancel();
      if (mounted) {
        setState(() {
          mqttConected = true;
          temp = event['temp'] ?? 0.0;
          humi = event['humi'] ?? 0.0;
        });
      }
    }, onError: (e) {
      if (kDebugMode) print('MQTT stream error: $e');
      if (mounted) setState(() => mqttConected = false);
    });
  }

  @override
  void initState() {
    super.initState();
    final p = widget.probe;
    tempMinController.text = p.tempMin! == p.tempMin!.truncateToDouble() ? p.tempMin!.toInt().toString() : p.tempMin!.toStringAsFixed(2);
    tempMaxController.text = p.tempMax! == p.tempMax!.truncateToDouble() ? p.tempMax!.toInt().toString() : p.tempMax!.toStringAsFixed(2);
    humiMinController.text = p.humiMin.toString();
    humiMaxController.text = p.humiMax.toString();
    tempAdj = p.tempAdj ?? tempAdj;
    humiAdj = p.humiAdj ?? humiAdj;
    initMqTT();
  }

  @override
  void dispose() {
    final serial = widget.serial;
    _timer?.cancel();
    _timeout?.cancel();
    client.publish('$serial/temp', "off");
    client.publish('$mqttTopic/$serial/temp', "off");
    client.publish("$mqttTopic/$serial/${widget.probe.channel}/temp", "off");
    client.unsubscribe("$serial/temp/real");
    client.unsubscribe("$serial/${widget.probe.channel}/temp/real");
    client.disconnect();
    super.dispose();
  }

  Future<void> _onSave() async {
    if (!(formKey.currentState?.validate() ?? false)) return;
    showDialogConfirm(context, 'บันทึกข้อมูล', 'ท่านต้องการบันทึกข้อมูลหรือไม่?', () async {
      Navigator.pop(context);
      loadingWidget(context);
      try {
        final payload = Probe(
          tempAdj: tempAdj, tempMin: num.tryParse(tempMinController.text), tempMax: num.tryParse(tempMaxController.text),
          humiAdj: humiAdj, humiMin: num.tryParse(humiMinController.text), humiMax: num.tryParse(humiMaxController.text),
        );
        final result = await api.updateTempProbe(widget.probe.id!, payload);
        if (result) {
          client.publish('$mqttTopic/adj', "on");
          ShowSnackbar.snackbar(ContentType.success, "บันทึกข้อมูลสำเร็จ", "บันทึกข้อมูลสำเร็จ");
        }
      } on Exception catch (e) {
        if (kDebugMode) print(e);
        ShowSnackbar.snackbar(ContentType.failure, "เกิดข้อผิดพลาด", "ไม่สามารถบันทึกข้อมูลได้");
      } finally {
        if (mounted) Navigator.pop(context);
      }
    }, primaryColor, Color.fromRGBO(0, 191, 99, 1));
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: Column(
        children: [
          const SizedBox(height: 10),
          buildSectionCard(
            title: 'ช่วงอุณหภูมิ (°C)', icon: Icons.thermostat_rounded, iconColor: primaryColor,
            children: [
              Row(children: [
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('ต่ำสุด', style: TextStyle(fontSize: 14, color: Color.fromRGBO(78, 78, 78, 1))),
                  const SizedBox(height: 4),
                  SizedBox(
                    width: 90,
                    child: TextFormField(
                      controller: tempMinController,
                      validator: validateNum,
                      decoration: decorationTxtField(),
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: [_RangeInputFormatter()],
                    ),
                  ),
                ]),
                const SizedBox(width: 28),
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('สูงสุด', style: TextStyle(fontSize: 14, color: Color.fromRGBO(78, 78, 78, 1))),
                  const SizedBox(height: 4),
                  SizedBox(
                    width: 90,
                    child: TextFormField(
                      controller: tempMaxController,
                      validator: validateNum,
                      decoration: decorationTxtField(),
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: [_RangeInputFormatter()],
                    ),
                  ),
                ]),
              ]),
            ],
          ),
          const SizedBox(height: 10),

          buildSectionCard(
            title: 'ช่วงความชื้น (%)', icon: Icons.water_drop_rounded, iconColor: Colors.teal,
            children: [
              Row(children: [
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('ต่ำสุด', style: TextStyle(fontSize: 14, color: Color.fromRGBO(78, 78, 78, 1))),
                  const SizedBox(height: 4),
                  SizedBox(
                    width: 90,
                    child: TextFormField(
                      controller: humiMinController,
                      validator: validateHumi,
                      decoration: decorationTxtField(),
                      keyboardType: const TextInputType.numberWithOptions(signed: false, decimal: false),
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(3)],
                    ),
                  ),
                ]),
                const SizedBox(width: 28),
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('สูงสุด', style: TextStyle(fontSize: 14, color: Color.fromRGBO(78, 78, 78, 1))),
                  const SizedBox(height: 4),
                  SizedBox(
                    width: 90,
                    child: TextFormField(
                      controller: humiMaxController,
                      validator: validateHumi,
                      decoration: decorationTxtField(),
                      keyboardType: const TextInputType.numberWithOptions(signed: false, decimal: false),
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(3)],
                    ),
                  ),
                ]),
              ]),
            ],
          ),
          const SizedBox(height: 10),

          buildMqttStatusWidget(mqttConected: mqttConected, isTempAdj: isTempAdj, isHumiAdj: isHumiAdj, temp: temp, humi: humi, tempAdj: tempAdj, humiAdj: humiAdj,
            onTempAdjTap: () async {
              tempOld = temp;
              final v = await showSliderDialog(context, value: double.parse(tempAdj.toStringAsFixed(2)), min: tempDeviceMin, max: tempDeviceMax, title: 'ปรับค่าอุณหภูมิ Adjust', unit: '°C');
              if (v != null)  {
                setState(() { 
                  tempAdj = v != 0? adjustParse(temp, v, tempOld) : 0; isTempAdj = true;
                  if (kDebugMode) print("isTempAdj =  $tempAdj");
                });
              }
            },
            onHumiAdjTap: () async {
              humiOld = humi;
              final v = await showSliderDialog(context, value: double.parse(humiAdj.toStringAsFixed(2)), min: humiDeviceMin, max: humiDeviceMax, title: 'ปรับค่าความชื้น Adjust', unit: '%');
              if (v != null)  {
                setState(() {
                  humiAdj = v != 0? adjustParse(humi, v, humiOld) : 0; isHumiAdj = true;
                  if (kDebugMode) print("humiAdj =  $humiAdj");
                });
              }
            },
          ),
          const SizedBox(height: 70),

          InkWell(
            onTap: _onSave,
            child: Container(
              width: double.infinity, height: 50,
              decoration: BoxDecoration(color: const Color.fromRGBO(0, 191, 99, 1), borderRadius: BorderRadius.circular(15)),
              child: const Center(child: Text("บันทึก", style: TextStyle(fontSize: 26, color: Colors.white, fontWeight: FontWeight.bold))),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

String? validateNum(String? value) {
  if (value == null || value.isEmpty) return 'กรุณากรอกค่า';
  final n = double.tryParse(value);
  if (n == null) return 'ตัวเลขเท่านั้น';
  if (n < -40) return 'ขั้นต่ำ -40';
  if (n > 120) return 'สูงสุด 120';
  return null;
}

String? validateHumi(String? value) {
  if (value == null || value.isEmpty) return 'กรุณากรอกค่า';
  final n = int.tryParse(value);
  if (n == null) return 'ตัวเลขเท่านั้น';
  if (n < 0) return 'ขั้นต่ำ 0';
  if (n > 100) return 'สูงสุด 100';
  return null;
}

class _RangeInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue old, TextEditingValue newVal) {
    final text = newVal.text;
    if (text.isEmpty || text == '-') return newVal;

    final regex = RegExp(r'^-?\d{0,3}(\.\d{0,2})?$');
    if (regex.hasMatch(text)) return newVal;
    return old;
  }
}

double adjustParse(num current, num adj, num old) => double.parse((current + adj - old).toStringAsFixed(2));