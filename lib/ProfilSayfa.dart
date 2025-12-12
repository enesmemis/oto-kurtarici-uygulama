import 'package:flutter/material.dart';
class ProfilSayfa extends StatelessWidget {
  const ProfilSayfa({super.key});

  @override
  Widget build(BuildContext context) =>
      Scaffold(
        appBar: AppBar(
            title: const Text('Profil'), backgroundColor: Colors.orange[600]),
        body: Center(child: Text('Kullanıcı Profil Ekranı')),
      );
}