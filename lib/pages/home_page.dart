import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/counter_provider.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {

  final ApiService api = ApiService();
  final StorageService storage = StorageService();

  String dataTersimpan = "Belum ada data";
  TextEditingController controller = TextEditingController();

  @override
  Widget build(BuildContext context) {

    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Dashboard"),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [

            // ================= API =================
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    theme.colorScheme.primary.withOpacity(0.9),
                    theme.colorScheme.primary.withOpacity(0.6),
                  ],
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [

                  Row(
                    children: const [
                      Icon(Icons.cloud, color: Colors.white),
                      SizedBox(width: 10),
                      Text(
                        "Data Users",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 15),

                  FutureBuilder(
                    future: api.fetchData(),
                    builder: (context, snapshot) {
                      if (snapshot.hasData) {
                        final data = snapshot.data as List;

                        return Column(
                          children: data.map((user) {
                            return Container(
                              margin: const EdgeInsets.symmetric(vertical: 5),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: theme.colorScheme.primary.withOpacity(0.1),
                                  child: Icon(Icons.person, color: theme.colorScheme.primary),
                                ),
                                title: Text(user['name']),
                                subtitle: Text(user['username']),
                              ),
                            );
                          }).toList(),
                        );
                      } else if (snapshot.hasError) {
                        return const Text("Error", style: TextStyle(color: Colors.white));
                      }
                      return const CircularProgressIndicator(color: Colors.white);
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // ================= COUNTER =================
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Consumer<CounterProvider>(
                  builder: (context, provider, child) {
                    return Column(
                      children: [

                        Row(
                          children: const [
                            Icon(Icons.calculate),
                            SizedBox(width: 10),
                            Text(
                              "Counter",
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 20),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [

                            ElevatedButton(
                              onPressed: () {
                                provider.decrement();
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red.shade400,
                                shape: const CircleBorder(),
                                padding: const EdgeInsets.all(14),
                              ),
                              child: const Icon(Icons.remove),
                            ),

                            const SizedBox(width: 20),

                            Text(
                              "${provider.count}",
                              style: const TextStyle(
                                fontSize: 30,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            const SizedBox(width: 20),

                            ElevatedButton(
                              onPressed: () {
                                provider.increment();
                              },
                              style: ElevatedButton.styleFrom(
                                shape: const CircleBorder(),
                                padding: const EdgeInsets.all(14),
                              ),
                              child: const Icon(Icons.add),
                            ),
                          ],
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),

            const SizedBox(height: 20),

            // ================= STORAGE =================
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [

                    Row(
                      children: const [
                        Icon(Icons.save),
                        SizedBox(width: 10),
                        Text(
                          "Local Storage",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 15),

                    TextField(
                      controller: controller,
                      decoration: const InputDecoration(
                        labelText: "Masukkan Nama",
                      ),
                    ),

                    const SizedBox(height: 15),

                    Text(
                      dataTersimpan,
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),

                    const SizedBox(height: 15),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [

                        ElevatedButton.icon(
                          onPressed: () async {
                            await storage.saveData(controller.text);
                            setState(() {
                              dataTersimpan = controller.text;
                            });
                          },
                          icon: const Icon(Icons.save),
                          label: const Text("Simpan"),
                        ),

                        ElevatedButton.icon(
                          onPressed: () async {
                            String? data = await storage.loadData();
                            setState(() {
                              dataTersimpan = data ?? "Tidak ada data";
                            });
                          },
                          icon: const Icon(Icons.download),
                          label: const Text("Ambil"),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

          ],
        ),
      ),
    );
  }
}