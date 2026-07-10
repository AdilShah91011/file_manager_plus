import 'dart:io';
import 'package:ftpconnect/ftpconnect.dart';
import 'package:dartssh2/dartssh2.dart'; // Naya package
import '../../data/models/remote_location.dart';

class RemoteNetworkService {
  static Future<bool> testConnection({
    required RemoteType type,
    required String host,
    required int port,
    required String username,
    required String password,
  }) async {
    try {
      switch (type) {
        case RemoteType.ftp:
        // Aapka existing FTP logic
          FTPConnect ftpConnect = FTPConnect(
            host,
            port: port == 0 ? 21 : port,
            user: username.isEmpty ? 'anonymous' : username,
            pass: password,
            timeout: 5,
          );
          bool clientConnect = await ftpConnect.connect();
          if (clientConnect) {
            await ftpConnect.disconnect();
            return true;
          }
          return false;

        case RemoteType.sftp:
          final socket = await SSHSocket.connect(
            host,
            port == 0 ? 22 : port,
            timeout: const Duration(seconds: 5),
          );

          final client = SSHClient(
            socket,
            username: username,
            onPasswordRequest: () => password, // Password yahin pass hoga
          );

          // authenticated Future<void> hai — agar auth fail hua toh yeh throw karega,
          // jo bahar wale catch(e) block mein pakda jayega
          await client.authenticated;

          client.close();
          return true;

        case RemoteType.smb:
          final socket = await Socket.connect(host, port == 0 ? 445 : port, timeout: const Duration(seconds: 4));
          socket.destroy();
          return true;

        case RemoteType.localNetwork:
        case RemoteType.webdav:
          final client = HttpClient();
          client.connectionTimeout = const Duration(seconds: 4);
          final request = await client.getUrl(Uri.parse('http://$host:${port == 0 ? 80 : port}'));
          final response = await request.close();
          return response.statusCode >= 200;
      }
    } catch (e) {
      print("Network Connection Engine Refused: $e");
      return false;
    }
  }
}