import 'package:flutter/material.dart';

// ---------- MODEL: Store ----------
class Store {
  final String name;
  final String category;
  final String logoUrl;
  final double rating;
  final String distance;
  final bool isOpen;
  final bool isFavorite;
  final String date;


  const Store({
    required this.name,
    required this.category,
    required this.logoUrl,
    required this.rating,
    required this.distance,
    required this.isOpen,
    required this.isFavorite,
    required this.date,
  });

  factory Store.fromJson(Map<String, dynamic> json) {
    return Store(
      name: json['name'],
      category: json['category'],
      logoUrl: json['logoUrl'],
      rating: (json['rating'] as num).toDouble(),
      distance: json['distance'],
      isOpen: json['isOpen'],
      isFavorite: json['isFavorite'],
      date: json['date'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'category': category,
      'logoUrl': logoUrl,
      'rating': rating,
      'distance': distance,
      'isOpen': isOpen,
      'isFavorite': isFavorite,
      'date': date,
    };
  }
}

// ---------- WIDGET: StoreCard ----------
class StoreCard extends StatelessWidget {
  final Store store;

  const StoreCard({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 0),
      leading: CircleAvatar(
        backgroundImage: NetworkImage(store.logoUrl),
        radius: 24,
      ),
      title: Text(
        store.name,
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      subtitle: Text('${store.category}'),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.star, color: Colors.amber, size: 16),
              const SizedBox(width: 4),
              Text(store.rating.toStringAsFixed(1)),
            ],
          ),
          const SizedBox(height: 4),

          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.timer, color: Colors.grey, size: 16),
              const SizedBox(width: 4),
              Text(store.date),
            ],
          ),
        ],
      ),
    );
  }
}

// ---------- MAIN SCREEN: Comment ----------
class comment extends StatefulWidget {
  const comment({super.key});

  @override
  State<comment> createState() => _commentState();
}

class _commentState extends State<comment> {
  List<Store> popularStores = [];

  @override
  void initState() {
    super.initState();
    loadStoresFromJson(); // โหลดข้อมูล JSON
  }

  void loadStoresFromJson() {
    final List<Map<String, dynamic>> jsonData = [
      {
        "name": "Starbucks",
        "category": "ซักแล้วสวยนะนะนะนะนะนะนะนะ",
        "logoUrl": "https://i.pravatar.cc/300?img=4",
        "rating": 4.7,
        "distance": "1.2 Km",
        "isOpen": true,
        "isFavorite": true,
        "date": "8 Age 25",
      },
      {
        "name": "H&M",
        "category": "ซักแล้วสวยนะนะนะนะนะนะนะนะ",
        "logoUrl": "https://i.pravatar.cc/300?img=4",
        "rating": 4.7,
        "distance": "1.2 Km",
        "isOpen": true,
        "isFavorite": false,
        "date": "8 Age 25",
      },
      {
        "name": "Marks & Spencer",
        "category": "Clothing Retail",
        "logoUrl": "https://i.pravatar.cc/300?img=4",
        "rating": 4.7,
        "distance": "1.2 Km",
        "isOpen": true,
        "isFavorite": false,
        "date": "8 Age 25",
      },
    ];

    setState(() {
      popularStores = jsonData.map((json) => Store.fromJson(json)).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // Background gradient
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.orange.shade100, Colors.orange.shade50],
              ),
            ),
          ),

          // Content
          Positioned.fill(
            child: SafeArea(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    const SizedBox(height: 16),
                    const Text(
                      'Comment',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 24),
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: popularStores.length,
                      itemBuilder: (context, index) {
                        return Container(
                          margin: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          padding: const EdgeInsets.all(0),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.9),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.5),
                              width: 1,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 10,
                                offset: const Offset(0, 5),
                              ),
                            ],
                          ),
                          child: StoreCard(store: popularStores[index]),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Back Button
          Positioned(
            top: 10,
            left: 16,
            child: SafeArea(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.5),
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.black),
                  onPressed: () {
                    Navigator.pop(context);
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
