import 'package:flutter/material.dart';
import 'baglanti.dart';


class AppDrawer extends StatefulWidget {
  final List<Baglanti> menuelemanlari;

  const AppDrawer({super.key, required this.menuelemanlari});

  @override
  State<AppDrawer> createState() => AppDrawerState();
}

class AppDrawerState extends State<AppDrawer> {
  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(color: Colors.teal),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                const Icon(Icons.menu_open, color: Colors.white, size: 40),
                const SizedBox(height: 10),
                const Text(
                  "Menu",
                  style: TextStyle(color: Colors.white, fontSize: 20),
                ),
                Text(
                  "${widget.menuelemanlari.length} baglanti",
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
          ),
          ...widget.menuelemanlari.map((oge) => ListTile(
                leading: const Icon(Icons.arrow_right, color: Colors.teal),
                title: Text(oge.ad),
                subtitle: Text("Rota: ${oge.yol}"),
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Gidilecek yol: ${oge.yol}")),
                  );
                  Navigator.pop(context);
                },
              )),
        ],
      ),
    );
  }
}
