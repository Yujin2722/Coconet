//ignore_for_file: avoid_print

import 'dart:io';

class DroneController {
  RawDatagramSocket? udpSocket;
  final String telloIp = '192.168.10.1';
  final int telloPort = 8889;
  final int statePort = 8890;
  final int videoPort = 11111;

  Future<void> setupUDPClient() async {
    udpSocket = await RawDatagramSocket.bind(InternetAddress.anyIPv4, 0);
    udpSocket?.listen((event) {
      if (event == RawSocketEvent.read) {
        final datagram = udpSocket?.receive();
        if (datagram != null) {
          final message = String.fromCharCodes(datagram.data);
          print('Received: $message');
        }
      }
    });

    // Initiate SDK mode
    sendMessage('command');
  }

  void requestBatteryStatus(Function(String) callback) {
  setupUDPServer(statePort, (message) {
    final batteryRegex = RegExp(r'bat:(\d+);');
    final match = batteryRegex.firstMatch(message);
    if (match != null) {
      callback(match.group(1)!); // Pass the battery level to the callback
    } else {
      callback("N/A"); // Default to N/A if parsing fails
    }
  });
}

  void setupUDPServer(int port, Function(String) onMessageReceived) async {
    RawDatagramSocket.bind(InternetAddress.anyIPv4, port).then((socket) {
      socket.listen((event) {
        if (event == RawSocketEvent.read) {
          final datagram = socket.receive();
          if (datagram != null) {
            final message = String.fromCharCodes(datagram.data);
            onMessageReceived(message);
          }
        }
      });
    });
  }

  void sendMessage(String message) {
    udpSocket?.send(message.codeUnits, InternetAddress(telloIp), telloPort);
    print('Sent: $message');
  }

  // Movement commands
  void moveUp(int distance) => sendCommand("up $distance");
  void moveDown(int distance) => sendCommand("down $distance");
  void moveLeft(int distance) => sendCommand("left $distance");
  void moveRight(int distance) => sendCommand("right $distance");
  void moveForward(int distance) => sendCommand("forward $distance");
  void moveBack(int distance) => sendCommand("back $distance");
  void stop() => sendCommand("stop");

  // Helper function for sending the movement commands
  void sendCommand(String command) {
    sendMessage(command);
  }

   // Video stream control commands
  void startVideoStream() {
    sendMessage('streamon');  // Send a message to start the video stream
    print('Video stream started');
  }

  void stopVideoStream() {
    sendMessage('streamoff');  // Send a message to stop the video stream
    print('Video stream stopped');
  }

  void dispose() {
    udpSocket?.close();
  }
}