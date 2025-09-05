import 'package:flutter/material.dart';
import '../services/api_service.dart';

class ItemHistoryScreen extends StatelessWidget {
  final int itemId;
  final String itemName;
  const ItemHistoryScreen({super.key, required this.itemId, required this.itemName});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('History · $itemName')),
      body: FutureBuilder<List<dynamic>>(
        future: ApiService.getItemHistory(itemId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Failed: ${snapshot.error}'));
          }
          final data = snapshot.data ?? [];
          if (data.isEmpty) return const Center(child: Text('No history'));
          return ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: data.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, i) {
              final row = data[i];
              final type = (row['transaction_type'] ?? '').toString();
              final qty = row['quantity_changed'] ?? 0;
              final ts = (row['timestamp'] ?? '').toString();
              IconData icon;
              Color color;
              switch (type) {
                case 'stock_in': icon = Icons.call_received; color = Colors.greenAccent; break;
                case 'stock_out': icon = Icons.call_made; color = Colors.redAccent; break;
                default: icon = Icons.tune; color = Colors.amberAccent; break;
              }
              return Card(
                child: ListTile(
                  leading: Icon(icon, color: color),
                  title: Text(type),
                  subtitle: Text(ts),
                  trailing: Text('$qty'),
                ),
              );
            },
          );
        },
      ),
    );
  }
}




