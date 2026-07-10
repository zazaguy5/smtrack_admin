// ignore_for_file: constant_identifier_names

class MqttConf {
  static const String MQTT_SERVER = String.fromEnvironment('MQTT_SERVER');
  static const String MQTT_PORT = String.fromEnvironment('MQTT_PORT');
  static const String MQTT_USERNAME = String.fromEnvironment('MQTT_USERNAME');
  static const String MQTT_PASSWORD = String.fromEnvironment('MQTT_PASSWORD');
}
