import 'dart:async';
import 'package:awesome_snackbar_content/awesome_snackbar_content.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:smtrack_admin/const_value.dart';
import 'package:smtrack_admin/models/devices.dart';
import 'package:smtrack_admin/utils/api.dart';
import 'package:smtrack_admin/utils/mqtt.dart';
import 'package:smtrack_admin/utils/snackbar.dart';
import 'package:smtrack_admin/widgets/default_widget.dart';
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
  final api = Api();
  bool? mqttConected;
  Timer? _timer;
  String mqttTopic = "";
  Timer? _timeout;

  num tempAdj = 0, humiAdj = 0, temp = 0, humi = 0;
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
    final connected = await client.connect();

    if (!connected) {
      if (mounted) setState(() => mqttConected = false);
      return;
    }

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
    tempMinController.text = p.tempMin!.toStringAsFixed(2);
    tempMaxController.text = p.tempMax!.toStringAsFixed(2);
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
    loadingWidget(context);
    if (!formKey.currentState!.validate()) return Navigator.pop(context);
    final payload = Probe(
      tempAdj: tempAdj, tempMin: num.tryParse(tempMinController.text), tempMax: num.tryParse(tempMaxController.text),
      humiAdj: humiAdj, humiMin: num.tryParse(humiMinController.text), humiMax: num.tryParse(humiMaxController.text),
    );
    try {
      final result = await api.updateTempProbe(widget.probe.id!, payload);
      if (result && context.mounted) {
        Navigator.pop(context);
        ShowSnackbar.snackbar(ContentType.success, "บันทึกข้อมูลสำเร็จ", "บันทึกข้อมูลสำเร็จ");
      }
    } on Exception catch (e) {
      if (kDebugMode) print(e);
      if (context.mounted) {
        Navigator.pop(context);
        ShowSnackbar.snackbar(ContentType.failure, "เกิดข้อผิดพลาด", "ไม่สามารถบันทึกข้อมูลได้");
      }
    }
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
            children: [Row(children: [
              Expanded(child: buildFormField(label: 'ต่ำสุด', controller: tempMinController, validator: validateNum)),
              const SizedBox(width: 12),
              Expanded(child: buildFormField(label: 'สูงสุด', controller: tempMaxController, validator: validateNum)),
            ])],
          ),
          const SizedBox(height: 12),

          buildSectionCard(
            title: 'ช่วงความชื้น (%)', icon: Icons.water_drop_rounded, iconColor: Colors.teal,
            children: [Row(children: [
              Expanded(child: buildFormField(label: 'ต่ำสุด', controller: humiMinController, validator: validateHumi, isHumi: true)),
              const SizedBox(width: 12),
              Expanded(child: buildFormField(label: 'สูงสุด', controller: humiMaxController, validator: validateHumi, isHumi: true)),
            ])],
          ),
          const SizedBox(height: 20),

          buildMqttStatusWidget(mqttConected: mqttConected, temp: temp, humi: humi, tempAdj: tempAdj, humiAdj: humiAdj,
            onTempAdjTap: () async {
              final v = await showSliderDialog(context, value: double.parse(tempAdj.toString()), min: tempDeviceMin, max: tempDeviceMax, title: 'ปรับค่าอุณหภูมิ Adjust', unit: '°C');
              if (v != null) setState(() => tempAdj = v);
            },
            onHumiAdjTap: () async {
              final v = await showSliderDialog(context, value: double.parse(humiAdj.toString()), min: humiDeviceMin, max: humiDeviceMax, title: 'ปรับค่าความชื้น Adjust', unit: '%');
              if (v != null) setState(() => humiAdj = v);
            },
          ),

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