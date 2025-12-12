import 'package:flutter/material.dart';
import '../models/is_model.dart';

class IslerimSayfa extends StatelessWidget {
  final List<IsModel> isListesi;

  const IslerimSayfa({super.key, required this.isListesi});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("İşlerim"),
        backgroundColor: Colors.orange[600],
        centerTitle: true,
      ),

      body: isListesi.isEmpty
          ? Center(
        child: Text(
          "Henüz eklenmiş bir iş yok",
          style: TextStyle(fontSize: 18, color: Colors.grey[700]),
        ),
      )
          : ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: isListesi.length,
        itemBuilder: (context, index) {
          final item = isListesi[index];

          return Card(
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
            margin: const EdgeInsets.symmetric(vertical: 10),
            child: ListTile(
              contentPadding: const EdgeInsets.all(15),

              title: Text(
                "${item.baslangicIl}/${item.baslangicIlce} → ${item.varisIl}/${item.varisIlce}",
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),

              subtitle: Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  "Mesafe: ${item.mesafe.toStringAsFixed(2)} km\n"
                      "Fiyat: ₺${item.fiyat.toStringAsFixed(2)}",
                  style: const TextStyle(fontSize: 15),
                ),
              ),

              trailing: IconButton(
                icon: const Icon(Icons.delete, color: Colors.red),
                onPressed: () {
                  // Kullanıcıyı BottomNavScreen'e geri yönlendirip listeden silme işlemi orada yapılacak
                  Navigator.pop(context, index);
                },
              ),
            ),
          );
        },
      ),
    );
  }
}
