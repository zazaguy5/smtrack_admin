import 'package:flutter/material.dart';
import 'dart:async';

class ValueControl extends StatefulWidget {
  final num value;
  final bool isTemp;
  final Function() minus;
  final Function() add;
  const ValueControl({super.key, required this.value, required this.isTemp, required this.minus, required this.add});

  @override
  State<ValueControl> createState() => _ValueControlState();
}

class _ValueControlState extends State<ValueControl> {
  Timer? _timer;

  void startTimer(Function() action) {
    action();
    _timer = Timer.periodic(const Duration(milliseconds: 100), (_) => action());
  }

  void stopTimer() {
    _timer?.cancel();
    _timer = null;
  }

  @override
  void dispose() {
    stopTimer();
    super.dispose();
  }

  Widget builtButton(Color color, String icon, Function() action) {
    return GestureDetector(
      onTap: action,
      onLongPress: () => startTimer(action),
      onLongPressUp: () => stopTimer(),
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(10)
        ),
        child: Center(child: Image.asset(icon, color: Colors.white, height: 15, width: 15)),
      ),
    );
  } 

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        builtButton(Colors.red, "assets/images/minus.png", widget.minus),
        const SizedBox(width: 5),
        Container(
          width: 80,
          height: 50,
          decoration: BoxDecoration(
            color: Colors.grey,
            borderRadius: BorderRadius.circular(10)
          ),
          child: Center(child: Text(widget.isTemp? "${widget.value.toStringAsFixed(1)}°" : "${widget.value}%", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),),
        ),
        const SizedBox(width: 5),
        builtButton(Colors.green, "assets/images/plus.png", widget.add),
      ],
    );
  }
}