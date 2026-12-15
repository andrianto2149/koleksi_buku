import 'package:flutter/material.dart';

class EmptyWidget extends StatelessWidget {
  const EmptyWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.menu_book_outlined,
            size: 64,
            color: Colors.grey,
          ),
          SizedBox(height: 12),
          Text(
            'Belum ada buku',
            style: TextStyle(fontSize: 16),
          ),
          SizedBox(height: 6),
          Text(
            'Silakan tambahkan buku koleksimu.',
          ),
        ],
      ),
    );
  }
}
