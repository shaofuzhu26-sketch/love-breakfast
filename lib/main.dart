import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'imac_map_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 初始化 Supabase（使用老師提供的雲端資料庫）[cite: 29]
  await Supabase.initialize(
    url: 'https://etlcecsyzghvguiocuvg.supabase.co',
    anonKey: 'sb_publishable_A-nBQhCBgirUgMcuYQ2cqg_F-8z_79s',
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '世新大學導覽系統',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class HomeButtonItem {
  final String title;
  final IconData icon;
  final Color color;

  const HomeButtonItem({
    required this.title,
    required this.icon,
    required this.color,
  });
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final buttons = const [
      HomeButtonItem(title: 'Btn 1', icon: Icons.school, color: Colors.blue),
      HomeButtonItem(title: 'Btn 2', icon: Icons.newspaper, color: Colors.orange),
      HomeButtonItem(title: 'Btn 3', icon: Icons.calendar_today, color: Colors.green),
      HomeButtonItem(title: 'Btn 4', icon: Icons.restaurant, color: Colors.red),
      HomeButtonItem(title: 'Btn 5', icon: Icons.directions_bus, color: Colors.teal),
      HomeButtonItem(title: 'Btn 6', icon: Icons.local_library, color: Colors.brown),
      HomeButtonItem(title: 'Btn 7', icon: Icons.notifications, color: Colors.amber),
      HomeButtonItem(title: 'Btn 8', icon: Icons.info, color: Colors.indigo),
      // 配合 PPT 第 24 頁將按鈕改為「校園資訊」
      HomeButtonItem(title: '校園資訊', icon: Icons.map, color: Colors.deepPurple),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('首頁'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: GridView.count(
          crossAxisCount: 3,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          children: buttons.map((item) {
            return ElevatedButton(
              style: ElevatedButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                padding: const EdgeInsets.all(8),
              ),
              onPressed: () {
                if (item.title == '校園資訊') {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ImacMapPage(),
                    ),
                  );
                }
              },
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(item.icon, size: 32, color: item.color),
                  const SizedBox(height: 8),
                  Text(
                    item.title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 14),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}