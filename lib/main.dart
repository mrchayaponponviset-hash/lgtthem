import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      // กำหนด Theme เบื้องต้นให้ดูทันสมัยขึ้น
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.red),
      home: const MoviePage(),
    );
  }
}

class MoviePage extends StatefulWidget {
  const MoviePage({super.key});

  @override
  State<MoviePage> createState() => _MoviePageState();
}

class _MoviePageState extends State<MoviePage> {
  late Future<List<dynamic>> _movieFuture;

  @override
  void initState() {
    super.initState();
    _movieFuture = fetchShows();
  }

  Future<List<dynamic>> fetchShows() async {
    // ค้นหา iron man ตามที่คุณต้องการ
    final url = Uri.parse('https://api.tvmaze.com/search/shows?q=iron%20man');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to load shows');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // แก้ไขหัวข้อให้เหมือนในรูปภาพที่คุณส่งมา
        title: const Text("Let's Go to the Movies"),
        centerTitle: false, // ปรับให้ชิดซ้ายตามสไตล์ในรูป
      ),
      body: FutureBuilder<List<dynamic>>(
        future: _movieFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return const Center(child: Text('เกิดข้อผิดพลาดในการโหลดข้อมูล'));
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('ไม่พบข้อมูลภาพยนตร์'));
          }

          final shows = snapshot.data!;

          return ListView.builder(
            itemCount: shows.length,
            itemBuilder: (context, index) {
              final show = shows[index]['show'];

              return Card(
                elevation: 0.5, // ปรับเงาให้ดูบางลง สบายตาขึ้น
                margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(
                    10,
                  ), // เพิ่มระยะห่างภายใน
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(4), // ทำมุมมนให้รูปภาพ
                    child: show['image'] != null
                        ? Image.network(
                            show['image']['medium'],
                            width: 60,
                            height: 90,
                            fit: BoxFit.cover,
                          )
                        : Container(
                            width: 60,
                            color: Colors.grey,
                            child: const Icon(Icons.movie, color: Colors.white),
                          ),
                  ),
                  title: Text(
                    show['name'],
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    show['summary']?.replaceAll(RegExp(r'<[^>]*>'), '') ??
                        'ไม่มีเรื่องย่อ',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
