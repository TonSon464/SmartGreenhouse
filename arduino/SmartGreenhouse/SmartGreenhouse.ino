#include <WiFiS3.h>
#include <DHT.h>
#include <LiquidCrystal_I2C.h>
#include <ArduinoJson.h>
#include <Wire.h>
#include <EEPROM.h>

#define SOIL_PIN A0
#define LDR_PIN A1
#define DHT_PIN 2
#define RELAY_PIN 7
#define GROW_LIGHT_PIN 8
#define DHTTYPE DHT22

const char AP_SSID[] = "SmartGreenhouse-Setup";
const char AP_PASS[] = "";

DHT dht(DHT_PIN, DHTTYPE);
LiquidCrystal_I2C lcd(0x27, 16, 2);
WiFiServer server(80);

const int SOIL_DRY = 620;
const int SOIL_WET = 300;
const int LDR_DARK = 0;
const int LDR_BRIGHT = 900;
const int SOIL_THRESHOLD_LOW = 35;
const int SOIL_THRESHOLD_HIGH = 55;
const int RELAY_ON = LOW;
const int RELAY_OFF = HIGH;

const int EEPROM_SIZE = 256;
const int EE_MAGIC = 0;
const int EE_SSID_LEN = 4;
const int EE_SSID_DATA = 5;
const int EE_PASS_LEN = 37;
const int EE_PASS_DATA = 38;
const int EE_STATIC = 102;
const int EE_IP = 103;
const int SSID_MAX = 32;
const int PASS_MAX = 64;
const byte MAGIC[4] = {'G', 'H', 'S', '1'};

String savedSsid = "";
String savedPass = "";
byte savedIp[4] = {192, 168, 1, 50};
bool savedStatic = false;
bool apMode = false;
bool rebootPending = false;
bool serverStarted = false;
int staFailures = 0;

int soilRaw = 0;
int soilPct = 0;
int lightRaw = 0;
int lightPct = 0;
float temperature = NAN;
float humidity = NAN;
bool pumpState = false;
bool lightState = false;
bool autoMode = true;

unsigned long lastSensorRead = 0;
unsigned long lastWifiAttempt = 0;
unsigned long startTime = 0;

const unsigned long SENSOR_INTERVAL = 2000;
const unsigned long WIFI_RETRY_INTERVAL = 15000;

float safeFloat(float v) {
  return isnan(v) ? 0.0f : v;
}

String ipString() {
  IPAddress ip = WiFi.localIP();
  char buf[16];
  snprintf(buf, sizeof(buf), "%u.%u.%u.%u", ip[0], ip[1], ip[2], ip[3]);
  return String(buf);
}

void writeEepromString(int lenAddr, int dataAddr, const String& value, int maxLen) {
  int len = min((int)value.length(), maxLen);
  EEPROM.write(lenAddr, len);
  for (int i = 0; i < len; i++) EEPROM.write(dataAddr + i, value[i]);
  for (int i = len; i < maxLen; i++) EEPROM.write(dataAddr + i, 0);
}

String readEepromString(int lenAddr, int dataAddr, int maxLen) {
  int len = EEPROM.read(lenAddr);
  if (len < 0 || len > maxLen) return "";
  String out;
  for (int i = 0; i < len; i++) {
    char c = (char)EEPROM.read(dataAddr + i);
    if (c == 0) break;
    out += c;
  }
  return out;
}

bool loadCredentials() {
  for (int i = 0; i < 4; i++) {
    if (EEPROM.read(EE_MAGIC + i) != MAGIC[i]) return false;
  }
  savedSsid = readEepromString(EE_SSID_LEN, EE_SSID_DATA, SSID_MAX);
  savedPass = readEepromString(EE_PASS_LEN, EE_PASS_DATA, PASS_MAX);
  savedStatic = EEPROM.read(EE_STATIC) == 1;
  for (int i = 0; i < 4; i++) savedIp[i] = EEPROM.read(EE_IP + i);
  return savedSsid.length() > 0;
}

void saveCredentials(const String& ssid, const String& pass, bool useStatic, byte ip[4]) {
  for (int i = 0; i < 4; i++) EEPROM.write(EE_MAGIC + i, MAGIC[i]);
  writeEepromString(EE_SSID_LEN, EE_SSID_DATA, ssid, SSID_MAX);
  writeEepromString(EE_PASS_LEN, EE_PASS_DATA, pass, PASS_MAX);
  EEPROM.write(EE_STATIC, useStatic ? 1 : 0);
  for (int i = 0; i < 4; i++) EEPROM.write(EE_IP + i, ip[i]);
  savedSsid = ssid;
  savedPass = pass;
  savedStatic = useStatic;
  for (int i = 0; i < 4; i++) savedIp[i] = ip[i];
}

void clearCredentials() {
  for (int i = 0; i < 4; i++) EEPROM.write(EE_MAGIC + i, 0);
  savedSsid = "";
  savedPass = "";
}

void setPump(bool on) {
  pumpState = on;
  digitalWrite(RELAY_PIN, on ? RELAY_ON : RELAY_OFF);
}

void setLight(bool on) {
  lightState = on;
  digitalWrite(GROW_LIGHT_PIN, on ? HIGH : LOW);
}

String getParam(const String& query, const String& key) {
  int start = 0;
  while (start < (int)query.length()) {
    int amp = query.indexOf('&', start);
    if (amp < 0) amp = query.length();
    String pair = query.substring(start, amp);
    int eq = pair.indexOf('=');
    if (eq >= 0 && pair.substring(0, eq) == key) {
      String val = pair.substring(eq + 1);
      val.replace('+', ' ');
      return val;
    }
    start = amp + 1;
  }
  return "";
}

String buildStatusJson() {
  StaticJsonDocument<768> doc;
  doc["ok"] = true;
  doc["online"] = !apMode && WiFi.status() == WL_CONNECTED;
  doc["mode"] = autoMode ? "auto" : "manual";
  doc["ip"] = ipString();
  doc["uptime"] = (millis() - startTime) / 1000;
  JsonObject sensors = doc.createNestedObject("sensors");
  sensors["soilMoisture"] = soilPct;
  sensors["soilRaw"] = soilRaw;
  sensors["temperature"] = round(safeFloat(temperature) * 10) / 10.0;
  sensors["humidity"] = round(safeFloat(humidity) * 10) / 10.0;
  sensors["light"] = lightPct;
  sensors["lightRaw"] = lightRaw;
  JsonObject actuators = doc.createNestedObject("actuators");
  actuators["pump"] = pumpState;
  actuators["growLight"] = lightState;
  String out;
  serializeJson(doc, out);
  return out;
}

String buildSensorsJson() {
  StaticJsonDocument<512> doc;
  doc["ok"] = true;
  JsonObject sensors = doc.createNestedObject("sensors");
  sensors["soilMoisture"] = soilPct;
  sensors["soilRaw"] = soilRaw;
  sensors["temperature"] = round(safeFloat(temperature) * 10) / 10.0;
  sensors["humidity"] = round(safeFloat(humidity) * 10) / 10.0;
  sensors["light"] = lightPct;
  sensors["lightRaw"] = lightRaw;
  String out;
  serializeJson(doc, out);
  return out;
}

String wifiStatusJson() {
  StaticJsonDocument<512> doc;
  doc["ok"] = true;
  doc["mode"] = apMode ? "ap" : "sta";
  doc["needsSetup"] = apMode;
  doc["connected"] = apMode || WiFi.status() == WL_CONNECTED;
  doc["ssid"] = apMode ? AP_SSID : savedSsid;
  doc["ip"] = ipString();
  doc["apSsid"] = AP_SSID;
  doc["configured"] = savedSsid.length() > 0;
  String out;
  serializeJson(doc, out);
  return out;
}

String wifiScanJson() {
  StaticJsonDocument<2048> doc;
  doc["ok"] = true;
  JsonArray networks = doc.createNestedArray("networks");
  int count = WiFi.scanNetworks();
  if (count > 0) {
    for (int i = 0; i < min(count, 15); i++) {
      JsonObject item = networks.createNestedObject();
      item["ssid"] = String(WiFi.SSID(i));
      item["rssi"] = WiFi.RSSI(i);
    }
  }
  String out;
  serializeJson(doc, out);
  return out;
}

void sendResponse(WiFiClient& client, const String& body, const char* contentType = "application/json") {
  client.println("HTTP/1.1 200 OK");
  client.print("Content-Type: ");
  client.println(contentType);
  client.println("Access-Control-Allow-Origin: *");
  client.println("Access-Control-Allow-Methods: GET, POST, OPTIONS");
  client.println("Access-Control-Allow-Headers: Content-Type");
  client.print("Content-Length: ");
  client.println(body.length());
  client.println("Connection: close");
  client.println();
  client.print(body);
}

const char SETUP_PAGE[] PROGMEM = R"rawliteral(
<!doctype html><html><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Smart Greenhouse Setup</title><style>
body{font-family:system-ui;background:#eef7ee;color:#17331c;padding:1rem;max-width:460px;margin:auto}
.card{background:#fff;border-radius:12px;padding:1rem;margin:.6rem 0;box-shadow:0 2px 8px #0001}
h1{color:#2e7d32}label{display:block;margin:.6rem 0 .2rem}input{width:100%;padding:.6rem;border:1px solid #bbb;border-radius:8px;box-sizing:border-box}
button{padding:.7rem 1rem;border:0;border-radius:8px;background:#2e7d32;color:#fff;width:100%;font-weight:700}
</style></head><body><h1>Smart Greenhouse</h1><div class="card">
<p>Connect this phone to the <b>SmartGreenhouse-Setup</b> WiFi network, then enter your home WiFi details.</p>
<label>Network name (SSID)</label><input id="ssid" placeholder="Home WiFi name">
<label>Password</label><input id="pass" type="password" placeholder="WiFi password">
<label>Static IP (optional)</label><input id="ip" placeholder="192.168.1.50">
<p><button onclick="save()">Save &amp; Connect</button></p><p id="msg"></p>
</div><script>
async function save(){
 const b={ssid:document.getElementById('ssid').value,password:document.getElementById('pass').value,ip:document.getElementById('ip').value};
 document.getElementById('msg').textContent='Saving...';
 const r=await fetch('/api/wifi/config',{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify(b)});
 const d=await r.json();
 document.getElementById('msg').textContent=d.ok?'Saved! The board is restarting. Reconnect your phone to your home WiFi.':'Failed: '+JSON.stringify(d);
}
</script></body></html>
)rawliteral";

const char INDEX_PAGE[] PROGMEM = R"rawliteral(
<!doctype html><html><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Smart Greenhouse</title><style>
body{font-family:system-ui;background:#eef7ee;color:#17331c;padding:1rem;max-width:480px;margin:auto}
.card{background:#fff;border-radius:12px;padding:1rem;margin:.6rem 0;box-shadow:0 2px 8px #0001}
h1{color:#2e7d32}.big{font-size:2rem;font-weight:700}
button{padding:.6rem 1rem;margin:.2rem;border:0;border-radius:8px;background:#2e7d32;color:#fff}
</style></head><body><h1>Smart Greenhouse</h1>
<div class="card" id="sensors">Loading...</div>
<div class="card">
<button onclick="cmd('pump','on')">Pump ON</button><button onclick="cmd('pump','off')">Pump OFF</button>
<button onclick="cmd('light','on')">Light ON</button><button onclick="cmd('light','off')">Light OFF</button>
<button onclick="cmd('mode','auto')">Auto</button><button onclick="cmd('mode','manual')">Manual</button>
</div><script>
async function load(){const r=await fetch('/api/status');const d=await r.json();
document.getElementById('sensors').innerHTML='<div class="big">'+d.sensors.soilMoisture+'% soil</div><p>Temp '+d.sensors.temperature+' C | Hum '+d.sensors.humidity+'% | Light '+d.sensors.light+'%</p><p>Pump: '+(d.actuators.pump?'ON':'OFF')+' | Light: '+(d.actuators.growLight?'ON':'OFF')+' | Mode: '+d.mode+'</p>';}
async function cmd(k,v){const p=(k==='mode')?'mode':'state';await fetch('/api/'+k+'?'+p+'='+v);load();}
load();setInterval(load,3000);</script></body></html>
)rawliteral";

void readSensors() {
  soilRaw = analogRead(SOIL_PIN);
  long sp = map(soilRaw, SOIL_DRY, SOIL_WET, 0, 100);
  soilPct = (int)constrain(sp, 0, 100);
  lightRaw = analogRead(LDR_PIN);
  long lp = map(lightRaw, LDR_DARK, LDR_BRIGHT, 0, 100);
  lightPct = (int)constrain(lp, 0, 100);
  float t = dht.readTemperature();
  float h = dht.readHumidity();
  if (!isnan(t)) temperature = t;
  if (!isnan(h)) humidity = h;
}

void updateLCD() {
  lcd.clear();
  if (apMode) {
    lcd.setCursor(0, 0);
    lcd.print("Setup: GH-Setup");
    lcd.setCursor(0, 1);
    lcd.print("192.168.4.1");
    return;
  }
  lcd.setCursor(0, 0);
  lcd.print("T:");
  lcd.print(safeFloat(temperature), 1);
  lcd.print("C H:");
  lcd.print(safeFloat(humidity), 0);
  lcd.print("%");
  lcd.setCursor(0, 1);
  lcd.print("S:");
  lcd.print(soilPct);
  lcd.print("% L:");
  lcd.print(lightPct);
  lcd.print("% P:");
  lcd.print(pumpState ? "ON" : "OFF");
}

void startAP() {
  WiFi.disconnect();
  WiFi.config(IPAddress(0, 0, 0, 0));
  delay(300);
  uint8_t status = WiFi.beginAP(AP_SSID, AP_PASS, 1);
  apMode = (status == WL_AP_LISTENING);
  staFailures = 0;
  Serial.print("AP mode: ");
  Serial.println(apMode ? "started" : "failed");
}

void connectSTA() {
  apMode = false;
  if (savedStatic) {
    WiFi.config(IPAddress(savedIp[0], savedIp[1], savedIp[2], savedIp[3]));
  }
  WiFi.begin(savedSsid.c_str(), savedPass.c_str());
  unsigned long start = millis();
  while (WiFi.status() != WL_CONNECTED && millis() - start < 15000) {
    delay(500);
    Serial.print(".");
  }
  Serial.println();
}

void startNetwork() {
  if (loadCredentials()) connectSTA();
  if (WiFi.status() != WL_CONNECTED) startAP();
  if (!apMode) {
    Serial.print("Connected. IP: ");
    Serial.println(ipString());
  }
}

void applyCommand(const String& endpoint, const String& query, const String& body, const String& method) {
  if (endpoint == "/api/pump") {
    String state = getParam(query, "state");
    if (state == "on" || state == "1" || state == "true") { autoMode = false; setPump(true); }
    else if (state == "off" || state == "0" || state == "false") { autoMode = false; setPump(false); }
  } else if (endpoint == "/api/light") {
    String state = getParam(query, "state");
    if (state == "on" || state == "1" || state == "true") { autoMode = false; setLight(true); }
    else if (state == "off" || state == "0" || state == "false") { autoMode = false; setLight(false); }
  } else if (endpoint == "/api/mode") {
    String mode = getParam(query, "mode");
    if (mode == "auto") autoMode = true;
    else if (mode == "manual") autoMode = false;
  } else if (endpoint == "/api/command" && method == "POST") {
    StaticJsonDocument<256> cmd;
    if (!deserializeJson(cmd, body)) {
      if (cmd.containsKey("mode")) autoMode = cmd["mode"].as<String>() == "auto";
      if (cmd.containsKey("pump")) { autoMode = false; setPump(cmd["pump"].as<bool>()); }
      if (cmd.containsKey("growLight")) { autoMode = false; setLight(cmd["growLight"].as<bool>()); }
    }
  }
}

void handleClient(WiFiClient& client) {
  String request = "";
  unsigned long timeout = millis() + 2000;
  while (client.connected() && millis() < timeout) {
    if (client.available()) {
      request += (char)client.read();
      if (request.indexOf("\r\n\r\n") >= 0) break;
    }
    delay(1);
  }
  if (request.length() == 0) { client.stop(); return; }

  int firstSpace = request.indexOf(' ');
  int secondSpace = request.indexOf(' ', firstSpace + 1);
  if (firstSpace < 0 || secondSpace < 0) { client.stop(); return; }

  String method = request.substring(0, firstSpace);
  String path = request.substring(firstSpace + 1, secondSpace);
  String endpoint = path;
  String query = "";
  int q = path.indexOf('?');
  if (q >= 0) { endpoint = path.substring(0, q); query = path.substring(q + 1); }

  String body = "";
  int clIndex = request.indexOf("Content-Length:");
  if (clIndex >= 0) {
    int lineEnd = request.indexOf('\n', clIndex);
    int len = request.substring(clIndex + 15, lineEnd).toInt();
    unsigned long bodyTimeout = millis() + 1000;
    while (client.available() == 0 && millis() < bodyTimeout) delay(1);
    for (int i = 0; i < len && client.available(); i++) body += (char)client.read();
  }

  if (method == "OPTIONS") {
    sendResponse(client, "{\"ok\":true}");
  } else if (endpoint == "/api/wifi/status") {
    sendResponse(client, wifiStatusJson());
  } else if (endpoint == "/api/wifi/scan") {
    sendResponse(client, wifiScanJson());
  } else if (endpoint == "/api/wifi/reset") {
    clearCredentials();
    sendResponse(client, "{\"ok\":true,\"restarting\":true}");
    rebootPending = true;
  } else if (endpoint == "/api/wifi/config" && method == "POST") {
    StaticJsonDocument<256> cfg;
    DeserializationError err = deserializeJson(cfg, body);
    if (err) {
      sendResponse(client, "{\"ok\":false,\"error\":\"invalid json\"}");
    } else {
      String ssid = cfg["ssid"] | "";
      String pass = cfg["password"] | "";
      String ipText = cfg["ip"] | "";
      byte ip[4] = {192, 168, 1, 50};
      bool useStatic = false;
      if (ipText.length() > 0) {
        int a, b, c, d;
        if (sscanf(ipText.c_str(), "%d.%d.%d.%d", &a, &b, &c, &d) == 4) {
          ip[0] = a; ip[1] = b; ip[2] = c; ip[3] = d;
          useStatic = true;
        }
      }
      if (ssid.length() == 0) {
        sendResponse(client, "{\"ok\":false,\"error\":\"ssid required\"}");
      } else {
        saveCredentials(ssid, pass, useStatic, ip);
        sendResponse(client, "{\"ok\":true,\"restarting\":true}");
        rebootPending = true;
      }
    }
  } else if (endpoint == "/" || endpoint == "/index.html") {
    sendResponse(client, apMode ? String(SETUP_PAGE) : String(INDEX_PAGE), "text/html");
  } else if (endpoint == "/api/ping") {
    sendResponse(client, "{\"ok\":true,\"pong\":true}");
  } else if (endpoint == "/api/sensors") {
    sendResponse(client, buildSensorsJson());
  } else if (endpoint == "/api/status") {
    sendResponse(client, buildStatusJson());
  } else if (endpoint.startsWith("/api/")) {
    applyCommand(endpoint, query, body, method);
    sendResponse(client, buildStatusJson());
  } else {
    sendResponse(client, "{\"ok\":false,\"error\":\"not found\"}");
  }
  client.stop();
}

void setup() {
  Serial.begin(115200);
  pinMode(SOIL_PIN, INPUT);
  pinMode(LDR_PIN, INPUT);
  pinMode(RELAY_PIN, OUTPUT);
  pinMode(GROW_LIGHT_PIN, OUTPUT);
  Wire.begin();
  setPump(false);
  setLight(false);
  dht.begin();
  lcd.init();
  lcd.backlight();
  lcd.setCursor(0, 0);
  lcd.print("Smart Greenhouse");
  lcd.setCursor(0, 1);
  lcd.print("Starting...");
  startTime = millis();
  startNetwork();
}

void loop() {
  unsigned long now = millis();

  if (now - lastSensorRead >= SENSOR_INTERVAL) {
    lastSensorRead = now;
    readSensors();
    updateLCD();
    if (autoMode) {
      if (soilPct < SOIL_THRESHOLD_LOW) setPump(true);
      else if (soilPct > SOIL_THRESHOLD_HIGH) setPump(false);
    }
  }

  if (!apMode && WiFi.status() != WL_CONNECTED && now - lastWifiAttempt > WIFI_RETRY_INTERVAL) {
    lastWifiAttempt = now;
    staFailures++;
    WiFi.begin(savedSsid.c_str(), savedPass.c_str());
    if (staFailures >= 3) startAP();
  }

  if ((!apMode && WiFi.status() == WL_CONNECTED || apMode) && !serverStarted) {
    server.begin();
    serverStarted = true;
    Serial.print("HTTP ready: http://");
    Serial.println(ipString());
  }

  if (serverStarted) {
    WiFiClient client = server.available();
    if (client) handleClient(client);
  }

  if (rebootPending) {
    delay(700);
    NVIC_SystemReset();
  }
}
