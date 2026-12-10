import 'package:material_ui/material_ui.dart';

/// Lightweight localization for the app (English + Thai).
class AppStrings {
  final bool isThai;

  const AppStrings({required this.isThai});

  static const List<Locale> supportedLocales = [Locale('en'), Locale('th')];

  static const LocalizationsDelegate<AppStrings> delegate =
      _AppStringsDelegate();

  static AppStrings of(BuildContext context) {
    return Localizations.of<AppStrings>(context, AppStrings) ??
        const AppStrings(isThai: false);
  }

  String _pick(String en, String th) => isThai ? th : en;

  String get appName => _pick('Smart Greenhouse', 'สมาร์ทกรีนเฮาส์');
  String get dashboardPreview =>
      _pick('Dashboard preview', 'ตัวอย่างแดชบอร์ด');

  String get onboardingSubtitle => _pick(
        "Grow smarter. Let's add your greenhouse to the app — it takes about "
            '2 minutes.',
        'ปลูกพืชอย่างชาญฉลาด มาเพิ่มโรงเรือนของคุณในแอปกัน — '
            'ใช้เวลาประมาณ 2 นาที',
      );

  String get beforeYouStart => _pick('Before you start', 'ก่อนเริ่มต้น');
  String get needBoardOn =>
      _pick('Arduino UNO R4 WiFi, powered on', 'บอร์ด Arduino UNO R4 WiFi เปิดเครื่องอยู่');
  String get needPhoneWifi =>
      _pick('This phone, with WiFi turned on', 'โทรศัพท์เครื่องนี้ เปิด Wi-Fi อยู่');
  String get needHomeWifi =>
      _pick('A 2.4 GHz home WiFi network', 'เครือข่าย Wi-Fi บ้านแบบ 2.4 GHz');
  String get howItWorks => _pick('How it works', 'ขั้นตอนการทำงาน');
  String get addDevice => _pick('Add device', 'เพิ่มอุปกรณ์');
  String get previewTheDashboard =>
      _pick('Preview the dashboard', 'ดูตัวอย่างแดชบอร์ด');
  String get alreadySetItUp => _pick('I already set it up', 'ฉันตั้งค่าไว้แล้ว');

  String get manualConnectTitle =>
      _pick('Connect an existing board', 'เชื่อมต่อบอร์ดที่มีอยู่แล้ว');
  String get manualConnectBody => _pick(
        'Enter the IP address shown on the board LCD, or the public tunnel URL '
            'if you set one up.',
        'กรอกที่อยู่ IP ที่แสดงบนจอ LCD ของบอร์ด หรือ URL สาธารณะ '
            'หากคุณตั้งค่าไว้',
      );
  String get boardIpOrUrl => _pick('Board IP or URL', 'IP หรือ URL ของบอร์ด');
  String get boardIpHint =>
      _pick('192.168.1.50 or https://xxxx.ngrok.app', '192.168.1.50 หรือ https://xxxx.ngrok.app');
  String get enterBoardAddress =>
      _pick('Enter the board IP or a tunnel URL.', 'กรอก IP หรือ URL ของบอร์ด');
  String couldNotReachAddress(String url) => _pick(
        'Could not reach $url. Check the IP or URL and try again.',
        'ไม่สามารถเชื่อมต่อ $url ได้ ตรวจสอบ IP หรือ URL แล้วลองอีกครั้ง',
      );
  String get connect => _pick('Connect', 'เชื่อมต่อ');

  String get step1Title => _pick('Power on the board', 'เปิดเครื่องบอร์ด');
  String get step1Body => _pick(
        'Plug in the Arduino UNO R4 WiFi. The LCD lights up and shows the '
            'setup screen.',
        'เสียบ Arduino UNO R4 WiFi จอ LCD จะติดและแสดงหน้าจอตั้งค่า',
      );
  String get step2Title => _pick('Join the setup WiFi', 'เชื่อมต่อ Wi-Fi ตั้งค่า');
  String get step2Body => _pick(
        'On your phone, connect to "SmartGreenhouse-Setup". It is open, so no '
            'password is needed.',
        'บนโทรศัพท์ ให้เชื่อมต่อกับ "SmartGreenhouse-Setup" '
            'ซึ่งเป็นเครือข่ายเปิด ไม่ต้องใช้รหัสผ่าน',
      );
  String get step3Title => _pick('Add your home WiFi', 'เพิ่ม Wi-Fi บ้าน');
  String get step3Body => _pick(
        'Come back to this app, enter your 2.4 GHz WiFi name and password, and '
            'tap Save.',
        'กลับมายังแอปนี้ กรอกชื่อและรหัสผ่าน Wi-Fi 2.4 GHz แล้วกดบันทึก',
      );

  String get pairingHelpTitle => _pick("Can't find your board?", 'หาบอร์ดไม่เจอใช่ไหม?');
  String get helpJoinTitle =>
      _pick('Join "SmartGreenhouse-Setup"', 'เชื่อมต่อ "SmartGreenhouse-Setup"');
  String get helpJoinBody => _pick(
        'It is an open network with no password. If your phone refuses to stay '
            'connected, turn off mobile data first.',
        'เป็นเครือข่ายเปิดไม่มีรหัสผ่าน หากโทรศัพท์ไม่ยอมเชื่อมต่อ '
            'ให้ปิดข้อมูลเคลื่อนที่ก่อน',
      );
  String get helpPowerTitle => _pick('Check the power', 'ตรวจสอบแหล่งจ่ายไฟ');
  String get helpPowerBody => _pick(
        'Use a 5V USB supply. The LCD should be lit and show the setup address '
            '192.168.4.1.',
        'ใช้แหล่งจ่าย USB 5V จอ LCD ควรสว่างและแสดงที่อยู่ตั้งค่า 192.168.4.1',
      );
  String get helpResetTitle => _pick('Reset the board WiFi', 'รีเซ็ต Wi-Fi ของบอร์ด');
  String get helpResetBody => _pick(
        'Press the reset button on the board, or call /api/wifi/reset, then '
            'search again.',
        'กดปุ่มรีเซ็ตบนบอร์ด หรือเรียก /api/wifi/reset แล้วค้นหาอีกครั้ง',
      );

  String get lookingForGreenhouse =>
      _pick('Looking for your greenhouse…', 'กำลังค้นหาโรงเรือนของคุณ…');
  String get keepBoardNear => _pick(
        'Keep the board powered on and this phone near it.',
        'เปิดบอร์ดไว้และถือโทรศัพท์ไว้ใกล้ ๆ',
      );
  String get noDeviceFound => _pick('No device found yet', 'ยังไม่พบอุปกรณ์');
  String get putInPairingMode => _pick(
        'Put the board in pairing mode, then search again.',
        'ทำให้บอร์ดอยู่ในโหมดจับคู่ แล้วค้นหาอีกครั้ง',
      );
  String get searchAgain => _pick('Search again', 'ค้นหาอีกครั้ง');
  String get setUpManually => _pick('Set up manually', 'ตั้งค่าด้วยตนเอง');
  String get enterSetupManually =>
      _pick('Enter setup manually', 'เข้าสู่การตั้งค่าด้วยตนเอง');
  String get deviceName => _pick('Smart Greenhouse', 'สมาร์ทกรีนเฮาส์');
  String get readyToSetUp => _pick('Ready to set up', 'พร้อมตั้งค่า');
  String connectedTo(String? ssid) => _pick(
        'Connected${ssid != null && ssid.isNotEmpty ? ' · $ssid' : ''}',
        'เชื่อมต่อแล้ว${ssid != null && ssid.isNotEmpty ? ' · $ssid' : ''}',
      );
  String get setUpHomeWifi => _pick('Set up home WiFi', 'ตั้งค่า Wi-Fi บ้าน');
  String get openDashboard => _pick('Open dashboard', 'เปิดแดชบอร์ด');
  String get boardNeedsWifi => _pick(
        'This board needs your home WiFi details.',
        'บอร์ดนี้ต้องใช้ข้อมูล Wi-Fi บ้านของคุณ',
      );
  String get boardOnlineReady => _pick(
        'This board is online and ready to use.',
        'บอร์ดนี้ออนไลน์และพร้อมใช้งาน',
      );

  String get connectionSetup =>
      _pick('Connection setup', 'ตั้งค่าการเชื่อมต่อ');
  String get online => _pick('Online', 'ออนไลน์');
  String get offline => _pick('Offline', 'ออฟไลน์');
  String get previewMode => _pick('Preview mode', 'โหมดตัวอย่าง');
  String get previewBody => _pick(
        'Sample data. Connect a board to control it.',
        'ข้อมูลตัวอย่าง เชื่อมต่อบอร์ดเพื่อควบคุม',
      );
  String get offlineLastKnown =>
      _pick('Offline — showing last known data', 'ออฟไลน์ — แสดงข้อมูลล่าสุด');
  String get retry => _pick('Retry', 'ลองใหม่');
  String get boardNotConnected =>
      _pick('Board not connected', 'บอร์ดไม่ได้เชื่อมต่อ');
  String get boardNotConnectedBody => _pick(
        "We can't reach your greenhouse right now. Check that the board is "
            'powered on and that this phone is on the same WiFi.',
        'ไม่สามารถเชื่อมต่อโรงเรือนของคุณได้ในขณะนี้ '
            'ตรวจสอบว่าบอร์ดเปิดเครื่องและโทรศัพท์อยู่ใน Wi-Fi เดียวกัน',
      );
  String get tryAgain => _pick('Try again', 'ลองอีกครั้ง');
  String get findMyDevice => _pick('Find my device', 'ค้นหาอุปกรณ์ของฉัน');
  String get setupSteps => _pick('Setup steps', 'ขั้นตอนการตั้งค่า');

  String get liveSensors => _pick('Live sensors', 'ข้อมูลเซ็นเซอร์');
  String get soilMoisture => _pick('Soil moisture', 'ความชื้นดิน');
  String get temperature => _pick('Temperature', 'อุณหภูมิ');
  String get humidity => _pick('Humidity', 'ความชื้น');
  String get lightLevel => _pick('Light level', 'ระดับแสง');
  String get controls => _pick('Controls', 'การควบคุม');
  String get waterPump => _pick('Water pump', 'ปั๊มน้ำ');
  String get running => _pick('Running', 'กำลังทำงาน');
  String get idle => _pick('Idle', 'หยุด');
  String get growLight => _pick('Grow light', 'ไฟปลูกพืช');
  String get onLabel => _pick('On', 'เปิด');
  String get offLabel => _pick('Off', 'ปิด');
  String get automationMode => _pick('Automation mode', 'โหมดอัตโนมัติ');
  String get autoMode => _pick('Auto', 'อัตโนมัติ');
  String get manualMode => _pick('Manual', 'กำหนดเอง');
  String arduinoIp(String ip) =>
      _pick('Arduino IP: $ip', 'IP ของ Arduino: $ip');
  String statusLine(int uptime, String mode, int poll) => _pick(
        'Uptime: ${uptime}s • Mode: $mode • Poll: ${poll}s',
        'ทำงานมา: ${uptime}s • โหมด: $mode • อัปเดตทุก ${poll}s',
      );

  String get connectGreenhouse =>
      _pick('Connect Greenhouse', 'เชื่อมต่อกรีนเฮาส์');
  String get useMockServer => _pick('Use mock server', 'ใช้เซิร์ฟเวอร์จำลอง');
  String get connectToTheBoard =>
      _pick('Connect to the board', 'เชื่อมต่อกับบอร์ด');
  String get wifiStep1 =>
      _pick('1. Open your phone WiFi settings.', '1. เปิดการตั้งค่า Wi-Fi บนโทรศัพท์');
  String get wifiStep2 => _pick(
        '2. Connect to "SmartGreenhouse-Setup".',
        '2. เชื่อมต่อกับ "SmartGreenhouse-Setup"',
      );
  String get wifiStep3 => _pick(
        '3. Come back here and enter your home WiFi.',
        '3. กลับมาที่นี่แล้วกรอก Wi-Fi บ้านของคุณ',
      );
  String get chooseWifi => _pick('Choose your WiFi', 'เลือก Wi-Fi ของคุณ');
  String get tapNetwork => _pick(
        'Tap your home WiFi to connect.',
        'แตะ Wi-Fi บ้านของคุณเพื่อเชื่อมต่อ',
      );
  String get scanAgain => _pick('Scan again', 'ค้นหาใหม่');
  String get scanHint => _pick(
        'Make sure the board is powered on and nearby.',
        'ตรวจสอบว่าบอร์ดเปิดเครื่องและอยู่ใกล้ ๆ',
      );
  String signalStrength(int rssi) =>
      _pick('Signal $rssi dBm', 'สัญญาณ $rssi dBm');
  String get joinAnotherNetwork =>
      _pick('Join another network', 'เชื่อมต่อเครือข่ายอื่น');
  String get chooseFromList => _pick('Choose from list', 'เลือกจากรายการ');
  String get networkName => _pick('Network name (SSID)', 'ชื่อเครือข่าย (SSID)');
  String get wifiPassword => _pick('WiFi password', 'รหัสผ่าน Wi-Fi');
  String get openNetworkHint => _pick(
        'Leave empty for open networks.',
        'เว้นว่างสำหรับเครือข่ายเปิด',
      );
  String get homeWifiName => _pick('Home WiFi name (SSID)', 'ชื่อ Wi-Fi บ้าน (SSID)');
  String get scanNetworks => _pick('Scan networks', 'ค้นหาเครือข่าย');
  String get homeWifiPassword =>
      _pick('Home WiFi password', 'รหัสผ่าน Wi-Fi บ้าน');
  String get staticIpOptional =>
      _pick('Static IP for the board (optional)', 'IP แบบคงที่สำหรับบอร์ด (ไม่บังคับ)');
  String get saveConnectBoard =>
      _pick('Save & Connect board', 'บันทึกและเชื่อมต่อบอร์ด');
  String get boardRebooting => _pick(
        'Board is rebooting into your home WiFi.',
        'บอร์ดกำลังรีสตาร์ทเข้าสู่ Wi-Fi บ้านของคุณ',
      );
  String get reconnectPhone => _pick(
        'Now reconnect your phone to your home WiFi, then tap Connect below.',
        'กลับมาเชื่อมต่อโทรศัพท์กับ Wi-Fi บ้าน แล้วกดเชื่อมต่อด้านล่าง',
      );
  String get boardAddressHome =>
      _pick('Board address on your home WiFi', 'ที่อยู่บอร์ดบน Wi-Fi บ้าน');
  String get staticIpTip => _pick(
        'Tip: give it a static IP above next time, or read the IP from the LCD '
            '/ Serial Monitor.',
        'เคล็ดลับ: ตั้ง IP แบบคงที่ด้านบนในครั้งถัดไป '
            'หรืออ่าน IP จากจอ LCD / Serial Monitor',
      );
  String get connectToBoardBtn => _pick('Connect to board', 'เชื่อมต่อบอร์ด');
  String get backToWifiSetup =>
      _pick('Back to WiFi setup', 'กลับไปตั้งค่า Wi-Fi');
  String get noBoardFoundFollow => _pick(
        'No board found. Follow the steps below.',
        'ไม่พบบอร์ด ทำตามขั้นตอนด้านล่าง',
      );
  String get remoteAccess => _pick(
        'Remote access (off your home WiFi)',
        'การเข้าถึงจากระยะไกล (นอก Wi-Fi บ้าน)',
      );
  String get remoteBody => _pick(
        'Expose the board with a tunnel such as Cloudflare Tunnel or ngrok, '
            'then paste the public URL here.',
        'เปิดพอร์ตบอร์ดด้วยทันเนล เช่น Cloudflare Tunnel หรือ ngrok '
            'แล้ววาง URL สาธารณะที่นี่',
      );
  String get publicTunnelUrl => _pick('Public / tunnel URL', 'URL สาธารณะ / ทันเนล');
  String get saveRemoteUrl =>
      _pick('Save remote URL', 'บันทึก URL ระยะไกล');
  String failedWith(String error) =>
      _pick('Failed: $error', 'ล้มเหลว: $error');
  String get couldNotReachBoardSetup => _pick(
        'Could not reach the board. Make sure your phone is connected to '
            'SmartGreenhouse-Setup.',
        'ไม่สามารถเชื่อมต่อบอร์ดได้ ตรวจสอบว่าโทรศัพท์เชื่อมต่อกับ '
            'SmartGreenhouse-Setup',
      );
  String get noNetworksFound => _pick(
        'No networks found. Type the name manually.',
        'ไม่พบเครือข่าย พิมพ์ชื่อเองได้',
      );
  String scanFailed(String url) => _pick(
        'Could not reach the board at $url. Connect your phone to '
            'SmartGreenhouse-Setup first.',
        'ไม่สามารถเข้าถึงบอร์ดที่ $url ได้ '
            'เชื่อมต่อโทรศัพท์กับ SmartGreenhouse-Setup ก่อน',
      );
  String get enterHomeWifiName =>
      _pick('Enter your home WiFi name (SSID).', 'กรอกชื่อ Wi-Fi บ้าน (SSID)');
  String get boardStillSetup => _pick(
        'The board is still in setup mode. Make sure your phone is on the home '
            'WiFi and the board has rebooted.',
        'บอร์ดยังอยู่ในโหมดตั้งค่า ตรวจสอบว่าโทรศัพท์อยู่ใน Wi-Fi บ้าน'
            'และบอร์ดรีสตาร์ทแล้ว',
      );
  String couldNotReachUrl(String url) => _pick(
        'Could not reach $url. Check the IP shown on the LCD or in the Serial '
            'Monitor.',
        'ไม่สามารถเข้าถึง $url ได้ ตรวจสอบ IP บนจอ LCD หรือ Serial Monitor',
      );
}

class _AppStringsDelegate extends LocalizationsDelegate<AppStrings> {
  const _AppStringsDelegate();

  @override
  bool isSupported(Locale locale) =>
      locale.languageCode == 'en' || locale.languageCode == 'th';

  @override
  Future<AppStrings> load(Locale locale) async {
    return AppStrings(isThai: locale.languageCode == 'th');
  }

  @override
  bool shouldReload(_AppStringsDelegate old) => false;
}
