import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        appBar: AppBar(title: const Text("Firebase Product")),
        body: const ProductDetail(), // <-- widget แสดงข้อมูล
      ),
    );
  }
}

class ProductDetail extends StatelessWidget {
  const ProductDetail({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<DocumentSnapshot>(
      future: FirebaseFirestore.instance
          .collection('products')
          .doc('p1') // <-- ชี้ไปที่ products/p1
          .get(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(child: Text("เกิดข้อผิดพลาดในการโหลดข้อมูล"));
        }
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (!snapshot.hasData || !snapshot.data!.exists) {
          return const Center(child: Text("ไม่พบข้อมูล"));
        }

        // แปลงข้อมูลจาก Firebase
        final data = snapshot.data!.data() as Map<String, dynamic>;
        final name = data['name'] ?? '-';
        final details = data['details'] ?? '-';
        final price = data['Price'] ?? 0;

        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text("ชื่อสินค้า: $name",
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              Text("รายละเอียด: $details", style: const TextStyle(fontSize: 18)),
              Text("ราคา: $price บาท", style: const TextStyle(fontSize: 18, color: Colors.green)),
            ],
          ),
        );
      },
    );
  }
}
