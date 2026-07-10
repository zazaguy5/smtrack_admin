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

  // ค่าที่แสดงบนหน้าจอ
  num adjTshow = 0, adjHshow = 0;
  // ค่า Adjust ปัจจุบันที่ผู้ใช้กรอก
  num adjTnew = 0, adjHnew = 0;
  // ค่าทีมาจาก API
  num adjTold = 0, adjHold = 0;
  // อุณหภูมิ Real Time
  num temp = 0, humi = 0;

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
    adjTold = p.tempAdj ?? 0;
    adjHold = p.humiAdj ?? 0;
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
        if (kDebugMode) {
          print("new adjust temp: $adjTshow");
          print("new adjust humi: $adjHshow");
        }
        
        final payload = Probe(
          tempAdj: adjTshow, tempMin: num.tryParse(tempMinController.text), tempMax: num.tryParse(tempMaxController.text),
          humiAdj: adjHshow, humiMin: num.tryParse(humiMinController.text), humiMax: num.tryParse(humiMaxController.text),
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

          mqttConected == null ? 
            buildStatusCard(icon: Icons.wifi_find_rounded, iconColor: primaryColor, title: 'กำลังเชื่อมต่อ...', subtitle: 'กรุณารอสักครู่', trailing: const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)))
            : mqttConected == false ? buildStatusCard(icon: Icons.wifi_off_rounded, iconColor: Colors.redAccent, title: 'เชื่อมต่อไม่สำเร็จ', subtitle: 'ไม่สามารถดึงค่าอุณหภูมิได้') :
            Column(
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                  decoration: BoxDecoration(
                    color: primaryColor.withValues(alpha: 0.05),
                    border: Border.all(color: primaryColor.withValues(alpha: 0.5)),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('อุณหภูมิจริง', style: TextStyle(fontSize: 13, color: Colors.grey.shade500)),
                              const SizedBox(height: 4),
                              Text("${temp.toStringAsFixed(2)} °C", style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: primaryColor)),
                            ],
                          ),

                          Icon(Icons.arrow_forward_ios_rounded, size: 20, color: Colors.black87),

                          InkWell(
                            onTap: () async {
                              final v = await showSliderDialog(context, value: isTempAdj? double.parse(adjTshow.toStringAsFixed(2)) : double.parse(adjTold.toStringAsFixed(2)), min: tempDeviceMin, max: tempDeviceMax, title: 'ปรับค่าอุณหภูมิ Adjust', unit: '°C');
                              if (v != null)  {
                                double value = adjustParse(v, adjTold);
                                setState(() {
                                  isTempAdj = true;
                                  adjTshow = v;
                                  adjTnew = value;
                                });
                                if (kDebugMode) {
                                  print("adj selected: $v, calculator: $value");
                                  print("adj new: $adjTshow");
                                }
                              }
                            },
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('หลังชดเชย', style: TextStyle(fontSize: 13, color: Colors.grey.shade500)),
                                Text("${(isTempAdj? temp + adjTnew : temp).toStringAsFixed(2)} °C", style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: primaryColor)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ]
                  ),
                ),
                const SizedBox(height: 12),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                  decoration: BoxDecoration(
                    color: Colors.teal.withValues(alpha: 0.05),
                    border: Border.all(color: Colors.teal.withValues(alpha: 0.5)),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('ความชื้นจริง', style: TextStyle(fontSize: 13, color: Colors.grey.shade500)),
                              const SizedBox(height: 4),
                              Text("${humi.toStringAsFixed(2)} %", style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: Colors.teal)),
                            ],
                          ),

                          Icon(Icons.arrow_forward_ios_rounded, size: 20, color: Colors.black87),

                          InkWell(
                            onTap: () async {
                              final v = await showSliderDialog(context, value: isHumiAdj? double.parse(adjHshow.toStringAsFixed(2)) : double.parse(adjHold.toStringAsFixed(2)), min: humiDeviceMin, max: humiDeviceMax, title: 'ปรับค่าความชื้น Adjust', unit: '%');
                              if (v != null)  {
                                double value = adjustParse(v, adjHold);
                                setState(() {
                                  isHumiAdj = true;
                                  adjHshow = v;
                                  adjHnew = value;
                                });
                                if (kDebugMode) {
                                  print("adj selected: $v, calculator: $value");
                                  print("adj new: $adjHshow");
                                }
                              }
                            },
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('หลังชดเชย', style: TextStyle(fontSize: 13, color: Colors.grey.shade500)),
                                Text("${(isHumiAdj? humi + adjHnew : humi).toStringAsFixed(2)} %", style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: Colors.teal)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ]
                  ),
                ),
              ],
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

double adjustParse(num adjNew, num adjOld) {
  return double.parse((adjNew - adjOld).toStringAsFixed(2));
}