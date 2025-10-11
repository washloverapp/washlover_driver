import 'package:flutter/material.dart';

// Model สำหรับข้อมูล Doctor
class Doctor {
  final String name;
  final String title;
  final String specialty;
  final String avatarUrl;
  final double rating;
  final int questions;

  const Doctor({
    required this.name,
    required this.title,
    required this.specialty,
    required this.avatarUrl,
    required this.rating,
    required this.questions,
  });

  // ฟังก์ชันช่วยแปลงจาก JSON (Map<String, dynamic>) เป็น Doctor
  factory Doctor.fromJson(Map<String, dynamic> json) {
    return Doctor(
      name: json['name'],
      title: json['title'],
      specialty: json['specialty'],
      avatarUrl: json['avatarUrl'],
      rating: (json['rating'] as num).toDouble(),
      questions: json['questions'],
    );
  }
}

class DoctorListPage extends StatelessWidget {
  // const DoctorListPage({super.key});

  // ข้อมูล Doctor แบบ JSON
  final List<Map<String, dynamic>> doctorsJson = const [
    {
      "name": "Louis",
      "title": "Deputy Chief Physician",
      "specialty": "Child and adult endocrine diseases",
      "avatarUrl": "https://i.pravatar.cc/150?img=12",
      "rating": 5.0,
      "questions": 99,
    },
    {
      "name": "Mark Perez",
      "title": "Indication",
      "specialty": "Child and adult endocrine diseases",
      "avatarUrl": "https://i.pravatar.cc/150?img=33",
      "rating": 3.0,
      "questions": 100,
    },
    {
      "name": "Louis",
      "title": "Gynecology",
      "specialty": "Child and adult endocrine diseases",
      "avatarUrl": "https://i.pravatar.cc/150?img=12",
      "rating": 4.0,
      "questions": 156,
    },
    {
      "name": "Louis",
      "title": "Gynecology",
      "specialty": "Child and adult endocrine diseases",
      "avatarUrl": "https://i.pravatar.cc/150?img=12",
      "rating": 4.0,
      "questions": 156,
    },
    {
      "name": "Louis",
      "title": "Gynecology",
      "specialty": "Child and adult endocrine diseases",
      "avatarUrl": "https://i.pravatar.cc/150?img=12",
      "rating": 4.0,
      "questions": 156,
    },
  ];

  // แปลง JSON เป็น List<Doctor>
  late final List<Doctor> doctors = doctorsJson
      .map((json) => Doctor.fromJson(json))
      .toList();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.orange.shade100,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    // Back button
                    Stack(
                      children: [
                        // ปุ่ม back มุมซ้ายบน
                        Align(
                          alignment: Alignment.topLeft,
                          child: Container(
                            margin: const EdgeInsets.all(
                              16,
                            ), // เพิ่มระยะห่างจากขอบ
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.5),
                              shape: BoxShape.circle,
                            ),
                            child: IconButton(
                              icon: const Icon(
                                Icons.arrow_back,
                                color: Colors.black,
                              ),
                              onPressed: () {
                                Navigator.pop(context);
                              },
                            ),
                          ),
                        ),

                        // ข้อความตรงกลาง
                        Align(
                          alignment: Alignment.topCenter,
                          child: Container(
                            margin: const EdgeInsets.only(
                              top: 24,
                            ), // ระยะห่างจากขอบบน
                            child: const Text(
                              'อันดับการทำงาน',
                              style: TextStyle(
                                fontSize: 20,
                                color: Colors.black,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),
                    // Doctor profile card (ตัวอย่าง)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.7),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.5),
                          width: 1,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 10,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Avatar
                              ClipRRect(
                                borderRadius: BorderRadius.circular(20),
                                child: Image.network(
                                  'https://i.pravatar.cc/150?img=12',
                                  width: 100,
                                  height: 100,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              const SizedBox(width: 16),
                              // Name and title
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Ding Rixiang',
                                      style: TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const Text(
                                      '098 7654 321',
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.grey,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    const Text(
                                      '5.0',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const Text(
                                      'คะแนน',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              // Add button
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Colors.orange.shade300.withOpacity(
                                    0.1,
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                ),

                                child: Icon(
                                  Icons.emoji_events,
                                  color: Colors.orange.shade300,
                                  size: 30,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          // Price section
                          const Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              PriceItem(price: '20', label: 'ออเดอร์'),
                              PriceItem(price: '60', label: 'ประหยัดเวลา'),
                              PriceItem(price: '80', label: 'เกินเวลา'),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              // Other doctors section
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Other ',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.blueGrey,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: doctors.length,
                      itemBuilder: (context, index) {
                        return DoctorCard(doctor: doctors[index]);
                      },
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
}

class PriceItem extends StatelessWidget {
  final String price;
  final String label;

  const PriceItem({super.key, required this.price, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          price,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        Text(
          label,
          style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
        ),
      ],
    );
  }
}

class DoctorCard extends StatelessWidget {
  final Doctor doctor;

  const DoctorCard({super.key, required this.doctor});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.7),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.5), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Card(
        elevation: 0,
        color: Colors.transparent, // เพื่อให้ใช้สีจาก Container
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Doctor avatar
              Column(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      doctor.avatarUrl,
                      width: 60,
                      height: 60,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(height: 8), // ระยะห่างระหว่างรูปกับ text
                  Container(
                    padding: EdgeInsets.only(
                      left: 10,
                      right: 10,
                      top: 0,
                      bottom: 0,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.orange.shade300.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '1',
                      style: TextStyle(
                        fontSize: 20,
                        color: Colors.orange.shade300,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(width: 16),
              // รายละเอียด doctor
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          doctor.name,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(width: 8),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'ออเดอร์',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '230',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'ประหยัดเวลา',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '230',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'เกินเวลา',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '230',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                    
                    Row(
                      children: [
                        RatingStars(rating: doctor.rating),
                        const SizedBox(width: 8),
                        Text(
                          '${doctor.rating.toStringAsFixed(1)} (${doctor.questions} questions)',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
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
}

class RatingStars extends StatelessWidget {
  final double rating;

  const RatingStars({super.key, required this.rating});

  @override
  Widget build(BuildContext context) {
    List<Widget> stars = [];
    int fullStars = rating.floor();
    for (int i = 0; i < 5; i++) {
      if (i < fullStars) {
        stars.add(const Icon(Icons.star, color: Colors.orange, size: 16));
      } else {
        stars.add(
          const Icon(Icons.star_border, color: Colors.orange, size: 16),
        );
      }
    }

    return Row(children: stars);
  }
}
