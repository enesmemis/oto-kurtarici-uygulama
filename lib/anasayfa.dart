import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart' show dotenv;
import 'package:http/http.dart' as http;
import '../models/is_model.dart';
import '../screens/bottomnavscreen.dart';

final apiKey = dotenv.env['GOOGLE_MAPS_API_KEY'] ?? '';

class Anasayfa extends StatefulWidget {
  final Function(IsModel)? isEkleCallback;

  const Anasayfa({super.key, this.isEkleCallback});

  @override
  _AnasayfaState createState() => _AnasayfaState();
}

class _AnasayfaState extends State<Anasayfa> {
  Map<String, dynamic> data = {};
  String? sIl, sIlce, vIl, vIlce;
  List<String> ilcelerBas = [];
  List<String> ilcelerVar = [];
  final kmCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    final jsonStr = await rootBundle.loadString('assets/iller_ilceler.json');
    data = jsonDecode(jsonStr);
    setState(() {});
  }

  List<String> ilList() => data.keys.toList();

  List<String> ilceList(String il) {
    return (data[il] as Map<String, dynamic>).keys.toList();
  }

  Map<String, double> coords(String il, String ilce) {
    final m = (data[il][ilce] as Map<String, dynamic>);
    return {'lat': m['lat'], 'lng': m['lng']};
  }

  double deg2(double d) => d * pi / 180;

  Future<double> apiMesafeGetir(String origin, String destination) async {
    final url = Uri.parse(
      'https://maps.googleapis.com/maps/api/distancematrix/json?units=metric&origins=$origin&destinations=$destination&key=$apiKey',
    );

    final response = await http.get(url);
    final jsonData = jsonDecode(response.body);

    final element = jsonData['rows'][0]['elements'][0];
    final distanceMeters = element['distance']['value'];
    return distanceMeters / 1000;
  }

  Future<void> hesap() async {
    if (sIl == null ||
        sIlce == null ||
        vIl == null ||
        vIlce == null ||
        kmCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lütfen tüm alanları doldurun!')),
      );
      return;
    }

    final fiyatKm = double.tryParse(kmCtrl.text);
    if (fiyatKm == null || fiyatKm <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Km başına ücret geçersiz!')),
      );
      return;
    }

    final s = coords(sIl!, sIlce!);
    final v = coords(vIl!, vIlce!);

    final origin = '${s['lat']},${s['lng']}';
    final destination = '${v['lat']},${v['lng']}';

    try {
      final distanceKm = await apiMesafeGetir(origin, destination);
      final totalPrice = distanceKm * fiyatKm;

      final yeniIs = IsModel(
        baslangicIl: sIl!,
        baslangicIlce: sIlce!,
        varisIl: vIl!,
        varisIlce: vIlce!,
        mesafe: distanceKm,
        fiyat: totalPrice,
      );

      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text("Sonuç"),
          content: Text(
            "Mesafe: ${distanceKm.toStringAsFixed(2)} km\n"
                "Fiyat: ${totalPrice.toStringAsFixed(2)} TL",
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Kapat"),
            ),
            TextButton(
              onPressed: () {
                widget.isEkleCallback?.call(yeniIs);
                Navigator.pop(context);// Anasayfa → BottomNavScreen
              },
              child: const Text("İş Ekle"),
            ),
          ],
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Hata: $e')));
    }
  }

  @override
  Widget build(BuildContext c) {
    final w = MediaQuery.of(c).size.width;
    final h = MediaQuery.of(c).size.height;

    return Scaffold(
      body: Stack(
        children: [
          Container(color: Colors.orange[600], width: w, height: h),
          Positioned(
              top: 80,
              left: 20,
              child: Text("OTO KURTARICI",
                  style: TextStyle(
                      fontSize: 29,
                      fontWeight: FontWeight.bold,
                      color: Color(0xff171851)))),

          Positioned(
            top: 20,
            right: 10,
            child: Image.asset("resimler/cekici_logo.png",
                height: 170, width: 170),
          ),

          Positioned(
            top: h * 0.20,
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
              ),
              padding: const EdgeInsets.all(15),
              child: ListView(
                children: [
                  const Text("Km Başına Ücret",
                      style:
                      TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 5),
                  TextField(
                      controller: kmCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                          border: OutlineInputBorder(), hintText: "0")),

                  const SizedBox(height: 20),

                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: sIl,
                          decoration: const InputDecoration(
                              labelText: 'Başlangıç İl',
                              border: OutlineInputBorder()),
                          items: ilList()
                              .map((e) =>
                              DropdownMenuItem(value: e, child: Text(e)))
                              .toList(),
                          onChanged: (v) {
                            setState(() {
                              sIl = v;
                              ilcelerBas = ilceList(v!);
                              sIlce = null;
                            });
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: sIlce,
                          decoration: const InputDecoration(
                              labelText: 'Başlangıç İlçe',
                              border: OutlineInputBorder()),
                          items: ilcelerBas
                              .map((e) =>
                              DropdownMenuItem(value: e, child: Text(e)))
                              .toList(),
                          onChanged: (v) {
                            setState(() => sIlce = v);
                          },
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: vIl,
                          decoration: const InputDecoration(
                              labelText: 'Varış İl',
                              border: OutlineInputBorder()),
                          items: ilList()
                              .map((e) =>
                              DropdownMenuItem(value: e, child: Text(e)))
                              .toList(),
                          onChanged: (v) {
                            setState(() {
                              vIl = v;
                              ilcelerVar = ilceList(v!);
                              vIlce = null;
                            });
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: vIlce,
                          decoration: const InputDecoration(
                              labelText: 'Varış İlçe',
                              border: OutlineInputBorder()),
                          items: ilcelerVar
                              .map((e) =>
                              DropdownMenuItem(value: e, child: Text(e)))
                              .toList(),
                          onChanged: (v) => setState(() => vIlce = v),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  SizedBox(
                    height: 70,
                    child: ElevatedButton(
                      onPressed: hesap,
                      style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.indigo[900],
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15))),
                      child: const Text("Hesapla",
                          style: TextStyle(color: Colors.white, fontSize: 20)),
                    ),
                  ),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}
