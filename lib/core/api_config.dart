class ApiConfig {
  static const String serverIp =
      '172.16.178.160'; // Change this to your computer's IP for real devices (e.g. '192.168.1.5')

  static String get baseUrl {
    return 'http://$serverIp:3000/api';
  }
}
