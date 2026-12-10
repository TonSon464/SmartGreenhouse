class SensorData {
  final int soilMoisture;
  final int soilRaw;
  final double temperature;
  final double humidity;
  final int light;
  final int lightRaw;

  const SensorData({
    required this.soilMoisture,
    required this.soilRaw,
    required this.temperature,
    required this.humidity,
    required this.light,
    required this.lightRaw,
  });

  factory SensorData.fromJson(Map<String, dynamic> json) {
    return SensorData(
      soilMoisture: (json['soilMoisture'] as num?)?.toInt() ?? 0,
      soilRaw: (json['soilRaw'] as num?)?.toInt() ?? 0,
      temperature: (json['temperature'] as num?)?.toDouble() ?? 0.0,
      humidity: (json['humidity'] as num?)?.toDouble() ?? 0.0,
      light: (json['light'] as num?)?.toInt() ?? 0,
      lightRaw: (json['lightRaw'] as num?)?.toInt() ?? 0,
    );
  }
}

class ActuatorState {
  final bool pump;
  final bool growLight;

  const ActuatorState({required this.pump, required this.growLight});

  factory ActuatorState.fromJson(Map<String, dynamic> json) {
    return ActuatorState(
      pump: json['pump'] as bool? ?? false,
      growLight: json['growLight'] as bool? ?? false,
    );
  }
}

class GreenhouseState {
  final bool online;
  final String mode;
  final String ip;
  final int uptime;
  final SensorData sensors;
  final ActuatorState actuators;

  const GreenhouseState({
    required this.online,
    required this.mode,
    required this.ip,
    required this.uptime,
    required this.sensors,
    required this.actuators,
  });

  factory GreenhouseState.demo() {
    return const GreenhouseState(
      online: false,
      mode: 'auto',
      ip: '192.168.1.50',
      uptime: 0,
      sensors: SensorData(
        soilMoisture: 42,
        soilRaw: 380,
        temperature: 24.6,
        humidity: 58.0,
        light: 72,
        lightRaw: 610,
      ),
      actuators: ActuatorState(pump: false, growLight: true),
    );
  }

  factory GreenhouseState.fromJson(Map<String, dynamic> json) {
    return GreenhouseState(
      online: json['online'] as bool? ?? false,
      mode: json['mode'] as String? ?? 'auto',
      ip: json['ip'] as String? ?? 'unknown',
      uptime: (json['uptime'] as num?)?.toInt() ?? 0,
      sensors: SensorData.fromJson(
        (json['sensors'] as Map?)?.cast<String, dynamic>() ?? const {},
      ),
      actuators: ActuatorState.fromJson(
        (json['actuators'] as Map?)?.cast<String, dynamic>() ?? const {},
      ),
    );
  }
}
