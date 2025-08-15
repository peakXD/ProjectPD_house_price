import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'House Price Estimator',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  double? age;
  double? distance;
  double? minimart;

  double? price;
  String? currency;
  bool loading = false;
  String? error;

  Future<void> calculatePrice() async {
    if (age == null || distance == null || minimart == null) {
      setState(() {
        error = 'กรุณากรอกข้อมูลให้ครบถ้วน';
      });
      return;
    }

    setState(() {
      loading = true;
      error = null;
      price = null;
      currency = null;
    });

    try {
      final response = await http.post(
        Uri.parse('http://127.0.0.1:8000/api/house'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'age': age,
          'distance': distance,
          'minimart': minimart,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          price = (data['price'] as num).toDouble();
          currency = data['currency'];
        });
      } else {
        setState(() {
          error = 'ไม่สามารถเชื่อมต่อกับ API หรือเกิดข้อผิดพลาดในการดึงข้อมูล';
        });
      }
    } catch (e) {
      setState(() {
        error = 'ไม่สามารถเชื่อมต่อกับ API หรือเกิดข้อผิดพลาดในการดึงข้อมูล';
      });
    } finally {
      setState(() {
        loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool disableButton =
        loading || age == null || distance == null || minimart == null;

    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 8,
                  spreadRadius: 2,
                ),
              ],
            ),
            width: 400,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  "ประเมินราคาบ้าน",
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),

                buildNumberField(
                  label: "อายุบ้าน (ปี)",
                  value: age,
                  hint: "0 - 120",
                  onChanged: (val) =>
                      setState(() => age = val.isEmpty ? null : double.tryParse(val)),
                ),

                buildNumberField(
                  label: "ระยะทางถึง MRT (เมตร)",
                  value: distance,
                  hint: "0 - 10000",
                  onChanged: (val) => setState(
                      () => distance = val.isEmpty ? null : double.tryParse(val)),
                ),

                buildNumberField(
                  label: "จำนวนร้านสะดวกซื้อใกล้เคียง",
                  value: minimart,
                  hint: "0 - 20",
                  onChanged: (val) => setState(
                      () => minimart = val.isEmpty ? null : double.tryParse(val)),
                ),

                const SizedBox(height: 20),

                ElevatedButton(
                  onPressed: disableButton ? null : calculatePrice,
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        disableButton ? Colors.blue[300] : Colors.blue,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Text(
                    loading ? "กำลังคำนวณ..." : "คำนวณราคา",
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),

                if (error != null) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.red[100],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      error!,
                      style: const TextStyle(color: Colors.red, fontSize: 16),
                    ),
                  ),
                ],

                if (price != null) ...[
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.green[50],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.green),
                    ),
                    child: Column(
                      children: [
                        const Text(
                          "ราคาประเมินบ้าน",
                          style: TextStyle(
                              fontSize: 20, fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "${price!.toStringAsFixed(0)} $currency",
                          style: const TextStyle(
                              fontSize: 26, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ]
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget buildNumberField({
    required String label,
    required double? value,
    required String hint,
    required Function(String) onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
          const SizedBox(height: 6),
          TextField(
            keyboardType: TextInputType.number,
            onChanged: onChanged,
            controller: TextEditingController(text: value?.toString() ?? ''),
            decoration: InputDecoration(
              hintText: hint,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 12),
            ),
          ),
        ],
      ),
    );
  }
}
