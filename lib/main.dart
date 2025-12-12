import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart' show dotenv;
import 'anasayfa.dart';
import 'IslerimSayfa.dart';
import 'ProfilSayfa.dart';
import 'screens/bottomnavscreen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env"); // .env dosyasını yükle
  runApp(const MyApp());
}



class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primaryColor: const Color(0xFFFF6B00)),
      home: const GirisEkrani(),
    );

  }
}

class GirisEkrani extends StatefulWidget {
  const GirisEkrani({super.key});

  @override
  State<GirisEkrani> createState() => _GirisYapState();
}

class _GirisYapState extends State<GirisEkrani> {
  bool beniHatirla = false;
  final tfKadi = TextEditingController();
  final tfSifre = TextEditingController();
  final user = 'admin';
  final pass = '123';

  void _girisYap() {
    if (tfKadi.text == user && tfSifre.text == pass) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (
            _) => const BottomNavScreen()), // const kaldırılamaz artık
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Kullanıcı adı veya şifre hatalı')),
      );
    }
  }

  @override
  Widget build(BuildContext context) =>
      Scaffold(
        backgroundColor: Colors.orange[600],
        body: SafeArea(
          child: SingleChildScrollView(
            child: Column(
              children: [
                Image.asset('resimler/giris_resim.png'),
                Container(
                  height: 500,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(
                        top: Radius.circular(30)),
                  ),
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Giriş Yap', style: TextStyle(
                          fontSize: 27, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 20),
                      TextField(
                        controller: tfKadi,
                        decoration: InputDecoration(
                          labelText: 'Kullanıcı Adı',
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10)),
                        ),
                      ),
                      const SizedBox(height: 20),
                      TextField(
                        controller: tfSifre,
                        obscureText: true,
                        decoration: InputDecoration(
                          labelText: 'Şifre',
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10)),
                        ),
                        onSubmitted: (_) => _girisYap(),
                      ),
                      SizedBox(height: 10,),
                      Row(
                        children: [
                          Checkbox(
                            value: beniHatirla,
                            onChanged: (v) => setState(() => beniHatirla = v!),
                          ),
                          const Text('Beni Hatırla'),
                        ],
                      ),
                      SizedBox(height: 10,),
                      SizedBox(
                        width: double.infinity,
                        height: 60,
                        child: ElevatedButton(
                          onPressed: _girisYap,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.indigo[900],
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(15))),
                          child: const Text(
                              'Giriş Yap', style: TextStyle(fontSize: 20,color: Colors.white)),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}
