import 'package:uuid/uuid.dart';

import '../../../protocol/domain/protocol_settings.dart';
import '../models/board_type.dart';
import '../models/code_snippet.dart';
import '../models/dashboard_layout.dart';

enum ProjectTemplate {
  rcCar,
  drone,
  sensorMonitor,
  homeController,
  robotArm,
  cameraRobot,
}

extension ProjectTemplateDetails on ProjectTemplate {
  String get title => switch (this) {
    ProjectTemplate.rcCar => 'RC Car',
    ProjectTemplate.drone => 'Drone',
    ProjectTemplate.sensorMonitor => 'Ultrasonic / Environmental Monitor',
    ProjectTemplate.homeController => 'LED / Relay Home Controller',
    ProjectTemplate.robotArm => 'Robot Arm',
    ProjectTemplate.cameraRobot => 'Camera Robot',
  };

  String get description => switch (this) {
    ProjectTemplate.rcCar =>
      'Drive controls, speed, lights, horn, and ultrasonic distance.',
    ProjectTemplate.drone =>
      'Flight controls and telemetry displays with confirmed arm/disarm.',
    ProjectTemplate.sensorMonitor =>
      'Temperature, humidity, and distance charts, gauges, and logging.',
    ProjectTemplate.homeController =>
      'Relay switches and configurable daily schedule controls.',
    ProjectTemplate.robotArm =>
      'Five servo controls and saved Home/Work poses.',
    ProjectTemplate.cameraRobot =>
      'Robot drive controls paired with the phone camera streamer.',
  };

  BoardType get board => BoardType.esp32;

  String get icon => switch (this) {
    ProjectTemplate.rcCar || ProjectTemplate.cameraRobot => 'directions_car',
    ProjectTemplate.drone || ProjectTemplate.robotArm => 'developer_board',
    ProjectTemplate.sensorMonitor => 'sensors',
    ProjectTemplate.homeController => 'memory',
  };

  List<String> get sensorBindings => switch (this) {
    ProjectTemplate.rcCar => const ['distance_cm'],
    ProjectTemplate.drone => const [
      'battery_v',
      'altitude_m',
      'yaw_deg',
      'pitch_deg',
      'roll_deg',
    ],
    ProjectTemplate.sensorMonitor => const [
      'distance_cm',
      'temperature_c',
      'humidity_pct',
    ],
    ProjectTemplate.homeController => const ['relay1', 'relay2'],
    ProjectTemplate.robotArm => const [],
    ProjectTemplate.cameraRobot => const ['battery_v'],
  };

  ProtocolSettings get protocolSettings => ProtocolSettings(
    parserType: ProtocolParserType.keyValue,
    lineName: 'value',
    keyValueSeparator: ':',
    keyValueUnits: switch (this) {
      ProjectTemplate.rcCar => const {'distance_cm': 'cm'},
      ProjectTemplate.drone => const {
        'battery_v': 'V',
        'altitude_m': 'm',
        'yaw_deg': 'deg',
        'pitch_deg': 'deg',
        'roll_deg': 'deg',
      },
      ProjectTemplate.sensorMonitor => const {
        'distance_cm': 'cm',
        'temperature_c': 'C',
        'humidity_pct': '%',
      },
      ProjectTemplate.homeController => const {'relay1': '', 'relay2': ''},
      ProjectTemplate.robotArm => const {},
      ProjectTemplate.cameraRobot => const {'battery_v': 'V'},
    },
  );

  String get wiringNote => switch (this) {
    ProjectTemplate.rcCar =>
      'ESP32 DevKit. TB6612FNG: PWMA=25, AIN1=26, AIN2=27, PWMB=14, '
          'BIN1=12, BIN2=13, STBY=33. HC-SR04 TRIG=5, ECHO=18 through a '
          'voltage divider. LEDs=2; active buzzer=4. Use a motor battery and '
          'common ground; never power motors from the ESP32 3V3 pin.',
    ProjectTemplate.drone =>
      'Safety/demo template only: it is not flight-control firmware. '
          'No motors or ESCs are driven. Bench-test telemetry and commands only. '
          'Do not connect propellers or use this as a flight controller. Failsafe: '
          'a real flight controller must disarm on command timeout, low battery, '
          'or link loss; this sample does not implement flight failsafes.',
    ProjectTemplate.sensorMonitor =>
      'ESP32 DevKit + HC-SR04: TRIG=5, ECHO=18 through a voltage divider. '
          'DHT22 DATA=4 with a 10 kOhm pull-up to 3.3 V. Share GND. '
          'Use a level shifter/divider on any 5 V sensor output.',
    ProjectTemplate.homeController =>
      'ESP32 DevKit + active-low relay module inputs on GPIO 25 and 26. '
          'Use an isolated, correctly rated relay module and separate supply. '
          'Mains wiring is hazardous; have a qualified person install it. '
          'Schedule requires Wi-Fi/NTP; configure credentials and UTC offset in '
          'the sketch (default is UTC).',
    ProjectTemplate.robotArm =>
      'ESP32 DevKit + servo signal pins GPIO 13, 14, 25, 26, 27. '
          'Power servos from a separate regulated supply sized for stall current; '
          'join grounds. Keep the arm clear during calibration.',
    ProjectTemplate.cameraRobot =>
      'ESP32 DevKit + TB6612FNG: PWMA=25, AIN1=26, AIN2=27, PWMB=14, '
          'BIN1=12, BIN2=13, STBY=33. The camera is the phone: start Camera '
          'sharing and use its MJPEG URL. Connect a battery voltage divider to '
          'GPIO 34 (100 kOhm from battery positive and 27 kOhm to GND). Use a '
          'motor battery and common ground.',
  };

  String get sketchName => switch (this) {
    ProjectTemplate.rcCar => 'rc_car_template.ino',
    ProjectTemplate.drone => 'drone_telemetry_template.ino',
    ProjectTemplate.sensorMonitor => 'environment_monitor_template.ino',
    ProjectTemplate.homeController => 'relay_schedule_template.ino',
    ProjectTemplate.robotArm => 'robot_arm_template.ino',
    ProjectTemplate.cameraRobot => 'camera_robot_template.ino',
  };

  String get sketch => switch (this) {
    ProjectTemplate.rcCar => _rcCarSketch,
    ProjectTemplate.drone => _droneSketch,
    ProjectTemplate.sensorMonitor => _sensorSketch,
    ProjectTemplate.homeController => _homeSketch,
    ProjectTemplate.robotArm => _armSketch,
    ProjectTemplate.cameraRobot => _cameraRobotSketch,
  };

  DashboardLayout get dashboardLayout {
    final widgets = switch (this) {
      ProjectTemplate.rcCar => _rcCarWidgets,
      ProjectTemplate.drone => _droneWidgets,
      ProjectTemplate.sensorMonitor => _sensorWidgets,
      ProjectTemplate.homeController => _homeWidgets,
      ProjectTemplate.robotArm => _armWidgets,
      ProjectTemplate.cameraRobot => _cameraRobotWidgets,
    };
    final page = DashboardPage(
      id: 'template-$name-main',
      name: 'Main',
      widgets: widgets,
    );
    return DashboardLayout(
      widgets: widgets,
      pages: [page],
      activePageId: page.id,
    );
  }

  String get projectNotes =>
      '$wiringNote\n\nConnection: add a USB serial profile at 115200 baud '
      '(or use a supported Wi-Fi transport). Select the matching sketch in '
      'Code Library and upload it to the ESP32. $serialBehavior\n\n'
      '$description';

  String get serialBehavior => switch (this) {
    ProjectTemplate.sensorMonitor =>
      'The sketch streams key:value sensor readings; it does not accept '
          'dashboard control commands.',
    ProjectTemplate.drone =>
      'The sketch sends demo telemetry and acknowledges safe demo commands '
          'without driving motors.',
    ProjectTemplate.homeController =>
      'The sketch streams relay state and accepts dashboard commands over '
          'Serial. Wi-Fi is used separately for NTP schedule time.',
    ProjectTemplate.rcCar ||
    ProjectTemplate.robotArm ||
    ProjectTemplate.cameraRobot =>
      'The sketch sends its configured telemetry over Serial and accepts '
          'dashboard commands.',
  };

  CodeSnippet createCodeSnippet(String projectId) => CodeSnippet(
    id: const Uuid().v4(),
    title: '$title — $sketchName',
    language: 'Arduino C++',
    fileName: sketchName,
    content: '// $title template\n// Pinout: $wiringNote\n\n$sketch',
    board: board,
    tags: ['template', name, 'esp32'],
    notes: '$description\n\n$serialBehavior',
    wiringNotes: wiringNote,
    libraries: RegExp(
      r'^#include\s*<([^>]+)>',
      multiLine: true,
    ).allMatches(sketch).map((match) => match.group(1)!).toSet().toList(),
    projectId: projectId,
  );
}

DashboardWidgetConfig _widget({
  required String id,
  required String type,
  required String label,
  required String icon,
  required int x,
  required int y,
  String command = '',
  String release = '',
  String stop = '',
  String binding = '',
  String unit = '',
  double min = 0,
  double max = 100,
  double initial = 0,
  double step = 1,
  bool momentary = true,
  bool confirm = false,
  List<String> options = const [],
  Map<String, String> voiceCommandMappings = const {},
}) => DashboardWidgetConfig(
  id: id,
  type: type,
  order: y * 2 + x ~/ 3,
  label: label,
  icon: icon,
  x: x,
  y: y,
  width: 3,
  height: type == 'chart' ? 2 : 1,
  commandTemplate: command,
  releaseCommandTemplate: release,
  stopCommandTemplate: stop,
  dataBinding: binding,
  unit: unit,
  minValue: min,
  maxValue: max,
  initialValue: initial,
  step: step,
  momentary: momentary,
  confirmBeforeCommand: confirm,
  options: options,
  phoneSensorSource: 'tilt',
  voiceCommandMappings: voiceCommandMappings,
);

final _rcCarWidgets = <DashboardWidgetConfig>[
  _widget(
    id: 'drive',
    type: 'joystick',
    label: 'Drive',
    icon: 'gamepad',
    x: 0,
    y: 0,
    command: 'DRIVE {x},{y}\n',
    stop: 'DRIVE 0,0\n',
  ),
  _widget(
    id: 'direction',
    type: 'dpad',
    label: 'D-Pad',
    icon: 'gamepad',
    x: 3,
    y: 0,
    command: 'DIRECTION {direction}\n',
    stop: 'DIRECTION stop\n',
  ),
  _widget(
    id: 'speed',
    type: 'slider',
    label: 'Speed',
    icon: 'speed',
    x: 0,
    y: 1,
    command: 'SPEED {value}\n',
    min: 0,
    max: 255,
    initial: 150,
    step: 5,
  ),
  _widget(
    id: 'lights',
    type: 'switch',
    label: 'Lights',
    icon: 'light',
    x: 3,
    y: 1,
    command: 'LIGHTS {value}\n',
  ),
  _widget(
    id: 'horn',
    type: 'button',
    label: 'Horn',
    icon: 'notifications',
    x: 0,
    y: 2,
    command: 'HORN {value}\n',
    release: 'HORN 0\n',
  ),
  _widget(
    id: 'distance',
    type: 'value',
    label: 'Distance',
    icon: 'sensors',
    x: 3,
    y: 2,
    binding: 'distance_cm',
    unit: 'cm',
  ),
  _widget(
    id: 'phone-tilt',
    type: 'phoneSensor',
    label: 'Tilt steering',
    icon: 'gamepad',
    x: 0,
    y: 3,
    command: 'DRIVE {x},{y}\n',
    stop: 'DRIVE 0,0\n',
    voiceCommandMappings: const {
      'forward': 'DRIVE 0,1\n',
      'backward': 'DRIVE 0,-1\n',
      'left': 'DRIVE -1,0\n',
      'right': 'DRIVE 1,0\n',
      'stop': 'DRIVE 0,0\n',
    },
  ),
];

final _droneWidgets = <DashboardWidgetConfig>[
  _widget(
    id: 'throttle',
    type: 'joystick',
    label: 'Throttle / Yaw',
    icon: 'gamepad',
    x: 0,
    y: 0,
    command: 'STICK left {x},{y}\n',
    stop: 'STICK left 0,0\n',
  ),
  _widget(
    id: 'pitch-roll',
    type: 'joystick',
    label: 'Pitch / Roll',
    icon: 'gamepad',
    x: 3,
    y: 0,
    command: 'STICK right {x},{y}\n',
    stop: 'STICK right 0,0\n',
  ),
  _widget(
    id: 'arm',
    type: 'switch',
    label: 'Arm / Disarm',
    icon: 'power',
    x: 0,
    y: 1,
    command: 'ARM {value}\n',
    confirm: true,
  ),
  _widget(
    id: 'battery',
    type: 'gauge',
    label: 'Battery',
    icon: 'speed',
    x: 3,
    y: 1,
    binding: 'battery_v',
    unit: 'V',
    min: 9,
    max: 13,
  ),
  _widget(
    id: 'altitude',
    type: 'value',
    label: 'Altitude',
    icon: 'speed',
    x: 0,
    y: 2,
    binding: 'altitude_m',
    unit: 'm',
  ),
  _widget(
    id: 'yaw',
    type: 'value',
    label: 'Yaw',
    icon: 'show_chart',
    x: 3,
    y: 2,
    binding: 'yaw_deg',
    unit: 'deg',
  ),
  _widget(
    id: 'pitch',
    type: 'value',
    label: 'Pitch',
    icon: 'show_chart',
    x: 0,
    y: 3,
    binding: 'pitch_deg',
    unit: 'deg',
  ),
  _widget(
    id: 'roll',
    type: 'value',
    label: 'Roll',
    icon: 'show_chart',
    x: 3,
    y: 3,
    binding: 'roll_deg',
    unit: 'deg',
  ),
];

final _sensorWidgets = <DashboardWidgetConfig>[
  _widget(
    id: 'temperature',
    type: 'chart',
    label: 'Temperature',
    icon: 'thermostat',
    x: 0,
    y: 0,
    binding: 'temperature_c',
    unit: 'C',
    min: -10,
    max: 60,
  ),
  _widget(
    id: 'humidity',
    type: 'chart',
    label: 'Humidity',
    icon: 'water_drop',
    x: 3,
    y: 0,
    binding: 'humidity_pct',
    unit: '%',
    min: 0,
    max: 100,
  ),
  _widget(
    id: 'distance',
    type: 'gauge',
    label: 'Distance',
    icon: 'sensors',
    x: 0,
    y: 2,
    binding: 'distance_cm',
    unit: 'cm',
    min: 0,
    max: 400,
  ),
  _widget(
    id: 'temperature-now',
    type: 'value',
    label: 'Temperature now',
    icon: 'thermostat',
    x: 3,
    y: 2,
    binding: 'temperature_c',
    unit: 'C',
  ),
  _widget(
    id: 'humidity-now',
    type: 'value',
    label: 'Humidity now',
    icon: 'water_drop',
    x: 0,
    y: 3,
    binding: 'humidity_pct',
    unit: '%',
  ),
  _widget(
    id: 'sensor-log',
    type: 'log',
    label: 'Incoming readings',
    icon: 'terminal',
    x: 3,
    y: 3,
  ),
];

final _homeWidgets = <DashboardWidgetConfig>[
  _widget(
    id: 'relay-one',
    type: 'switch',
    label: 'Relay 1',
    icon: 'power',
    x: 0,
    y: 0,
    command: 'RELAY 1 {value}\n',
  ),
  _widget(
    id: 'relay-two',
    type: 'switch',
    label: 'Relay 2',
    icon: 'power',
    x: 3,
    y: 0,
    command: 'RELAY 2 {value}\n',
  ),
  _widget(
    id: 'schedule',
    type: 'switch',
    label: 'Daily schedule',
    icon: 'terminal',
    x: 0,
    y: 1,
    command: 'SCHEDULE {value}\n',
  ),
  _widget(
    id: 'schedule-start',
    type: 'slider',
    label: 'Schedule start hour',
    icon: 'terminal',
    x: 3,
    y: 1,
    command: 'START {value}\n',
    min: 0,
    max: 23,
    initial: 8,
    step: 1,
  ),
  _widget(
    id: 'schedule-end',
    type: 'slider',
    label: 'Schedule end hour',
    icon: 'terminal',
    x: 0,
    y: 2,
    command: 'END {value}\n',
    min: 0,
    max: 23,
    initial: 18,
    step: 1,
  ),
  _widget(
    id: 'relay-state',
    type: 'value',
    label: 'Relay 1 state',
    icon: 'light',
    x: 3,
    y: 2,
    binding: 'relay1',
  ),
];

final _armWidgets = <DashboardWidgetConfig>[
  for (var index = 0; index < 5; index++)
    _widget(
      id: 'servo-$index',
      type: 'slider',
      label: 'Servo ${index + 1}',
      icon: 'tune',
      x: (index % 2) * 3,
      y: index ~/ 2,
      command: 'SERVO $index {value}\n',
      min: 0,
      max: 180,
      initial: 90,
      step: 1,
    ),
  _widget(
    id: 'pose-home',
    type: 'button',
    label: 'Home pose',
    icon: 'home',
    x: 0,
    y: 3,
    command: 'POSE HOME\n',
    release: 'POSE STOP\n',
  ),
  _widget(
    id: 'pose-work',
    type: 'button',
    label: 'Work pose',
    icon: 'gamepad',
    x: 3,
    y: 3,
    command: 'POSE WORK\n',
    release: 'POSE STOP\n',
  ),
];

final _cameraRobotWidgets = <DashboardWidgetConfig>[
  _widget(
    id: 'camera-drive',
    type: 'joystick',
    label: 'Drive',
    icon: 'gamepad',
    x: 0,
    y: 0,
    command: 'DRIVE {x},{y}\n',
    stop: 'DRIVE 0,0\n',
  ),
  _widget(
    id: 'camera-dpad',
    type: 'dpad',
    label: 'D-Pad',
    icon: 'gamepad',
    x: 3,
    y: 0,
    command: 'DIRECTION {direction}\n',
    stop: 'DRIVE 0,0\n',
  ),
  _widget(
    id: 'camera-speed',
    type: 'slider',
    label: 'Speed',
    icon: 'speed',
    x: 0,
    y: 1,
    command: 'SPEED {value}\n',
    min: 0,
    max: 255,
    initial: 140,
    step: 5,
  ),
  _widget(
    id: 'camera-stop',
    type: 'button',
    label: 'Emergency stop',
    icon: 'power',
    x: 3,
    y: 1,
    command: 'STOP\n',
    release: 'STOP\n',
  ),
  _widget(
    id: 'camera-battery',
    type: 'gauge',
    label: 'Battery',
    icon: 'speed',
    x: 0,
    y: 2,
    binding: 'battery_v',
    unit: 'V',
    min: 0,
    max: 16,
  ),
  _widget(
    id: 'camera-light',
    type: 'switch',
    label: 'Headlight',
    icon: 'light',
    x: 3,
    y: 2,
    command: 'LIGHT {value}\n',
  ),
];

const _rcCarSketch = r'''
#include <Arduino.h>

// ESP32 DevKit; TB6612FNG motor driver and HC-SR04. Bench test with wheels lifted.
constexpr int PWMA=25, AIN1=26, AIN2=27, PWMB=14, BIN1=12, BIN2=13;
constexpr int STBY=33, TRIG=5, ECHO=18, LIGHTS=2, HORN=4;
int speedValue=150;
void motor(int pwm,int in1,int in2,int value){ value=constrain(value,-255,255); digitalWrite(in1,value>=0); digitalWrite(in2,value<0); analogWrite(pwm,abs(value)); }
void drive(float x,float y){ int left=constrain((int)((y+x)*speedValue),-255,255); int right=constrain((int)((y-x)*speedValue),-255,255); motor(PWMA,AIN1,AIN2,left); motor(PWMB,BIN1,BIN2,right); }
void stopMotors(){ drive(0,0); }
void setup(){ Serial.begin(115200); pinMode(PWMA,OUTPUT); pinMode(AIN1,OUTPUT); pinMode(AIN2,OUTPUT); pinMode(PWMB,OUTPUT); pinMode(BIN1,OUTPUT); pinMode(BIN2,OUTPUT); pinMode(STBY,OUTPUT); digitalWrite(STBY,HIGH); pinMode(TRIG,OUTPUT); pinMode(ECHO,INPUT); pinMode(LIGHTS,OUTPUT); pinMode(HORN,OUTPUT); }
void loop(){
  static String line;
  while(Serial.available()){ char c=Serial.read(); if(c=='\n'){ if(line.startsWith("SPEED ")) speedValue=constrain(line.substring(6).toInt(),0,255); else if(line.startsWith("LIGHTS ")) digitalWrite(LIGHTS,line.endsWith("1")); else if(line.startsWith("HORN ")) digitalWrite(HORN,line.endsWith("1")); else if(line=="STOP" || line=="DIRECTION stop") stopMotors(); else if(line.startsWith("DRIVE ")){ int comma=line.indexOf(','); if(comma>0) drive(line.substring(6,comma).toFloat(),line.substring(comma+1).toFloat()); } else if(line.startsWith("DIRECTION ")){ String d=line.substring(10); if(d=="up") drive(0,1); else if(d=="down") drive(0,-1); else if(d=="left") drive(-1,0); else if(d=="right") drive(1,0); } line=""; } else if(line.length()<80) line+=c; }
  static unsigned long last=0; if(millis()-last>=250){ last=millis(); digitalWrite(TRIG,LOW); delayMicroseconds(2); digitalWrite(TRIG,HIGH); delayMicroseconds(10); digitalWrite(TRIG,LOW); float cm=pulseIn(ECHO,HIGH,25000)*0.0343f/2; Serial.printf("distance_cm:%.1f\n",cm); }
}
''';

const _droneSketch = r'''
#include <Arduino.h>

// SAFE TELEMETRY DEMO ONLY. This is not flight-control firmware and drives no motors.
bool armed=false; float yawDeg=0,pitchDeg=0,rollDeg=0;
void setup(){ Serial.begin(115200); }
void loop(){
  static String line;
  while(Serial.available()){ char c=Serial.read(); if(c=='\n'){ if(line.startsWith("ARM ")) { armed=line.endsWith("1"); Serial.println(armed?"SAFE_DEMO_ARMED":"SAFE_DEMO_DISARMED"); } else if(line=="STOP"){ armed=false; } else if(line.startsWith("STICK ")) { /* Demo accepts but never actuates motors. */ } line=""; } else if(line.length()<80) line+=c; }
  static unsigned long last=0; if(millis()-last>=500){ last=millis(); Serial.printf("battery_v:%.2f\naltitude_m:%.2f\nyaw_deg:%.1f\npitch_deg:%.1f\nroll_deg:%.1f\n",12.1f,0.0f,yawDeg,pitchDeg,rollDeg); }
}
''';

const _sensorSketch = r'''
#include <Arduino.h>
#include <DHT.h>

// Install the Adafruit DHT sensor library. HC-SR04 ECHO must be level-shifted to 3.3 V.
constexpr int TRIG=5,ECHO=18,DHT_PIN=4; DHT dht(DHT_PIN,DHT22);
void setup(){ Serial.begin(115200); pinMode(TRIG,OUTPUT); pinMode(ECHO,INPUT); dht.begin(); }
void loop(){ digitalWrite(TRIG,LOW); delayMicroseconds(2); digitalWrite(TRIG,HIGH); delayMicroseconds(10); digitalWrite(TRIG,LOW); float cm=pulseIn(ECHO,HIGH,25000)*0.0343f/2; float t=dht.readTemperature(),h=dht.readHumidity(); if(!isnan(t)&&!isnan(h)) Serial.printf("temperature_c:%.1f\nhumidity_pct:%.1f\n",t,h); Serial.printf("distance_cm:%.1f\n",cm); delay(500); }
''';

const _homeSketch = r'''
#include <Arduino.h>
#include <WiFi.h>
#include <time.h>

// Configure these locally; do not commit real credentials. Relay modules are hazardous.
const char* WIFI_SSID="YOUR_WIFI_SSID"; const char* WIFI_PASSWORD="YOUR_WIFI_PASSWORD";
constexpr long UTC_OFFSET_SECONDS=0; constexpr int RELAY1=25,RELAY2=26; bool scheduleEnabled=false,relay1=false,relay2=false; int startHour=8,endHour=18;
void setRelay(int pin,bool on){ digitalWrite(pin,on?LOW:HIGH); }
void setup(){ Serial.begin(115200); pinMode(RELAY1,OUTPUT); pinMode(RELAY2,OUTPUT); setRelay(RELAY1,false); setRelay(RELAY2,false); WiFi.begin(WIFI_SSID,WIFI_PASSWORD); configTime(UTC_OFFSET_SECONDS,0,"pool.ntp.org","time.nist.gov"); }
void loop(){
  static String line;
  while(Serial.available()){ char c=Serial.read(); if(c=='\n'){ if(line.startsWith("RELAY 1 ")) { relay1=line.endsWith("1"); setRelay(RELAY1,relay1); } else if(line.startsWith("RELAY 2 ")) { relay2=line.endsWith("1"); setRelay(RELAY2,relay2); } else if(line.startsWith("SCHEDULE ")) scheduleEnabled=line.endsWith("1"); else if(line.startsWith("START ")) startHour=constrain(line.substring(6).toInt(),0,23); else if(line.startsWith("END ")) endHour=constrain(line.substring(4).toInt(),0,23); line=""; } else if(line.length()<80) line+=c; }
  static unsigned long last=0; if(millis()-last>=1000){ last=millis(); struct tm now; if(scheduleEnabled && getLocalTime(&now,10)){ bool active=startHour<endHour ? now.tm_hour>=startHour&&now.tm_hour<endHour : now.tm_hour>=startHour||now.tm_hour<endHour; relay1=active; setRelay(RELAY1,active); } Serial.printf("relay1:%d\nrelay2:%d\n",relay1,relay2); }
}
''';

const _armSketch = r'''
#include <Arduino.h>
#include <ESP32Servo.h>

// Install ESP32Servo. Test without an attached arm first, with common ground.
constexpr int PINS[]={13,14,25,26,27}; Servo servos[5]; int angles[]={90,90,90,90,90};
void movePose(bool work){ const int pose[5]={work?45:90,work?120:90,work?60:90,work?110:90,work?30:90}; for(int i=0;i<5;i++){ angles[i]=pose[i]; servos[i].write(angles[i]); } }
void setup(){ Serial.begin(115200); for(int i=0;i<5;i++){ servos[i].attach(PINS[i],500,2500); servos[i].write(angles[i]); } }
void loop(){ static String line; while(Serial.available()){ char c=Serial.read(); if(c=='\n'){ if(line.startsWith("SERVO ")){ int space=line.indexOf(' ',6); if(space>0){ int index=line.substring(6,space).toInt(); int angle=constrain(line.substring(space+1).toInt(),0,180); if(index>=0&&index<5){ angles[index]=angle; servos[index].write(angle); } } } else if(line=="POSE HOME") movePose(false); else if(line=="POSE WORK") movePose(true); line=""; } else if(line.length()<80) line+=c; } }
''';

const _cameraRobotSketch = r'''
#include <Arduino.h>

// ESP32 motor demo. Phone camera is separate: start Camera > Phone hosts MJPEG.
constexpr int PWMA=25,AIN1=26,AIN2=27,PWMB=14,BIN1=12,BIN2=13,STBY=33,LIGHT=2,BATTERY_ADC=34; int speedValue=140;
void motor(int pwm,int in1,int in2,int value){ value=constrain(value,-255,255); digitalWrite(in1,value>=0); digitalWrite(in2,value<0); analogWrite(pwm,abs(value)); }
void drive(float x,float y){ motor(PWMA,AIN1,AIN2,(y+x)*speedValue); motor(PWMB,BIN1,BIN2,(y-x)*speedValue); }
void setup(){ Serial.begin(115200); const int pins[]={PWMA,AIN1,AIN2,PWMB,BIN1,BIN2,STBY,LIGHT}; for(int i=0;i<8;i++) pinMode(pins[i],OUTPUT); pinMode(BATTERY_ADC,INPUT); digitalWrite(STBY,HIGH); }
void loop(){ static String line; while(Serial.available()){ char c=Serial.read(); if(c=='\n'){ if(line.startsWith("SPEED ")) speedValue=constrain(line.substring(6).toInt(),0,255); else if(line.startsWith("LIGHT ")) digitalWrite(LIGHT,line.endsWith("1")); else if(line=="STOP") drive(0,0); else if(line.startsWith("DRIVE ")){ int comma=line.indexOf(','); if(comma>0) drive(line.substring(6,comma).toFloat(),line.substring(comma+1).toFloat()); } else if(line.startsWith("DIRECTION ")){ String d=line.substring(10); if(d=="up") drive(0,1); else if(d=="down") drive(0,-1); else if(d=="left") drive(-1,0); else if(d=="right") drive(1,0); } line=""; } else if(line.length()<80) line+=c; } static unsigned long last=0; if(millis()-last>=1000){ last=millis(); float battery=analogReadMilliVolts(BATTERY_ADC)*4.7f/1000.0f; Serial.printf("battery_v:%.2f\n",battery); } }
''';
