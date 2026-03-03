import 'package:flutter/material.dart';
import 'package:ios_ptt/ios_ptt.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> with PTChannelManagerDelegate {
  PTChannelManager? ptChannelManager;

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: const Text('iOS PTT Demo')),
        body: Container(
          width: double.infinity,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              TextButton(
                onPressed: () async {
                  ptChannelManager ??= await PTChannelManager.channelManager(this);
                },
                child: Text("创建", style: TextStyle(fontSize: 20)),
              ),

              TextButton(
                onPressed: () async {
                  ptChannelManager?.requestJoinChannel(PTChannelUUID, "张三");
                },
                child: Text("加入", style: TextStyle(fontSize: 20)),
              ),

              TextButton(
                onPressed: () async {
                  ptChannelManager?.leaveChannel(PTChannelUUID);
                },
                child: Text("离开", style: TextStyle(fontSize: 20)),
              ),

              TextButton(
                onPressed: () async {
                  ptChannelManager?.requestBeginTransmitting(PTChannelUUID);
                },
                child: Text("请求发送", style: TextStyle(fontSize: 20)),
              ),

              TextButton(
                onPressed: () async {
                  ptChannelManager?.stopTransmitting(PTChannelUUID);
                },
                child: Text("停止发送", style: TextStyle(fontSize: 20)),
              ),

              TextButton(
                onPressed: () async {
                  ptChannelManager?.setServiceStatus(PTChannelUUID, PTServiceStatus.ready);
                },
                child: Text("服务正常", style: TextStyle(fontSize: 20)),
              ),

              TextButton(
                onPressed: () async {
                  ptChannelManager?.setServiceStatus(PTChannelUUID, PTServiceStatus.connecting);
                },
                child: Text("连接中", style: TextStyle(fontSize: 20)),
              ),

              TextButton(
                onPressed: () async {
                  ptChannelManager?.setServiceStatus(PTChannelUUID, PTServiceStatus.unavailable);
                },
                child: Text("服务不可用", style: TextStyle(fontSize: 20)),
              ),
              TextButton(
                onPressed: () async {
                  ptChannelManager?.setActiveRemoteParticipant(PTChannelUUID, "李四");
                },
                child: Text("设置远程讲话人", style: TextStyle(fontSize: 20)),
              ),
              TextButton(
                onPressed: () async {
                  ptChannelManager?.setDeactiveRemoteParticipant(PTChannelUUID);
                },
                child: Text("设置远程讲话人为空", style: TextStyle(fontSize: 20)),
              ),

              TextButton(
                onPressed: () async {
                  print(await ptChannelManager?.activeChannelUUID);
                },
                child: Text("activeUUID", style: TextStyle(fontSize: 20)),
              ),
              TextButton(
                onPressed: () async {
                  ptChannelManager?.dispose();
                  ptChannelManager = null;
                },
                child: Text("dispose", style: TextStyle(fontSize: 20)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
