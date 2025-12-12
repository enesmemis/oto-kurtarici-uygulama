import 'package:flutter/material.dart';
import 'package:oto_kurtarici_uygulama/anasayfa.dart';
import 'package:oto_kurtarici_uygulama/islerimsayfa.dart';
import '../models/is_model.dart';

class BottomNavScreen extends StatefulWidget {
  const BottomNavScreen({Key? key}) : super(key: key);

  @override
  State<BottomNavScreen> createState() => _BottomNavScreenState();
}

class _BottomNavScreenState extends State<BottomNavScreen> {
  int _currentIndex = 0;

  // BURADA GLOBAL İŞ LİSTESİ TUTULUYOR
  List<IsModel> isListem = [];

  @override
  Widget build(BuildContext context) {
    final List<Widget> _screens = [
      // Anasayfa’ya callback gönderiyoruz
      Anasayfa(
        isEkleCallback: (yeniIs) {
          setState(() {
            isListem.add(yeniIs);
          });
        },
      ),

      // İşlerim sayfasına güncel listeyi gönderiyoruz
      IslerimSayfa(isListesi: isListem),
    ];

    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        selectedItemColor: Colors.orange[600],
        unselectedItemColor: Colors.grey,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Anasayfa',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.work),
            label: 'İşlerim',
          ),
        ],
      ),
    );
  }
}
