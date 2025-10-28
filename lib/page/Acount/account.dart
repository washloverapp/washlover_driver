import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:washlover_driver/page/Acount/comment.dart';
import 'package:washlover_driver/page/Acount/controller.dart';
import 'package:washlover_driver/page/home/ffff.dart';
import 'package:washlover_driver/page_route/controller.dart';
import 'package:washlover_driver/service/api_status_controller.dart';
import 'package:washlover_driver/theme/custom_themes.dart';

class account extends ConsumerStatefulWidget {
  const account({super.key});

  @override
  ConsumerState<account> createState() => _accountState();
}

class _accountState extends ConsumerState<account> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(apiStatusProvider.notifier).get();
      ref.read(getProfileProvider.notifier).get();
    });
  }

  @override
  Widget build(BuildContext context) {
    final getProfile = ref.watch(getProfileProvider);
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
                colors: [xColors.color1, Colors.orange.shade50],
              ),
            ),
          ),
          getProfile.when(
            data: (profile) {
              return Positioned.fill(
                child: SafeArea(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        const SizedBox(height: 50),
                        // Profile section
                        Center(
                          child: Column(
                            children: [
                              Container(
                                width: 150,
                                height: 150,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white.withOpacity(0.8),
                                    width: 5,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.1),
                                      blurRadius: 10,
                                      offset: const Offset(0, 5),
                                    ),
                                  ],
                                ),
                                child: ClipOval(
                                  child: Image.network(
                                    'https://i.pravatar.cc/300?img=4',
                                    fit: BoxFit.cover,
                                    width: 150,
                                    height: 150,
                                  ),
                                ),
                              ),
                              SizedBox(height: 16),
                              Text(
                                profile['nickname'] ?? '',
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.7),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: Colors.white.withOpacity(0.5),
                                    width: 1,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.account_box, color: Colors.amber.shade700, size: 20),
                                    const SizedBox(width: 8),
                                    Text(
                                      profile['role'] ?? '',
                                      style: TextStyle(fontSize: 16, color: Colors.black54),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                        // Stats section
                        Container(
                          padding: const EdgeInsets.symmetric(vertical: 20),
                          margin: const EdgeInsets.symmetric(horizontal: 24),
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
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              StatItem(
                                order: profile['points'].toString(),
                                label: 'แต้มสะสม',
                                color: xColors.color2,
                              ),
                              SizedBox(width: 40),
                              StatItem(
                                order: profile['balance'].toString(),
                                label: 'ยอดเงิน',
                                color: Color(0xFF64B5F6),
                              ),
                              SizedBox(width: 40),
                              StatItem(
                                order: profile['service_count'].toString(),
                                label: 'จำนวนครั้งที่ใช้บริการ',
                                color: xColors.color4,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                        // Menu section
                        Container(
                          margin: const EdgeInsets.symmetric(horizontal: 24),
                          padding: const EdgeInsets.all(20),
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
                          child: Column(
                            children: [
                              MenuItem(
                                icon: Icons.comment,
                                label: profile['device_id'] ?? '',
                                iconColor: Colors.blue.shade300,
                                onTap: () {
                                  print('รีวิวถูกแตะ!');
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (context) => const comment()),
                                  );
                                },
                              ),
                              MenuItem(
                                icon: Icons.timelapse,
                                label: profile['last_active'] ?? '',
                                iconColor: xColors.color2,
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (context) => DoctorListPage()),
                                  );
                                },
                              ),
                              MenuItem(
                                icon: Icons.pin_drop,
                                label:
                                    profile['last_latitude'].toString() +
                                    ', ' +
                                    profile['last_longitude'].toString(),
                                iconColor: xColors.color1,
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (context) => DoctorListPage()),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                        // Phone number button
                        Container(
                          margin: const EdgeInsets.symmetric(horizontal: 24),
                          width: double.infinity,
                          height: 60,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [xColors.color2, Colors.orange.shade500],
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                            ),
                            borderRadius: BorderRadius.circular(30),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.orange.withOpacity(0.3),
                                blurRadius: 10,
                                offset: const Offset(0, 5),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.phone, color: Colors.white, size: 24),
                              SizedBox(width: 8),
                              Text(
                                profile['phone'] ?? '',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        InkWell(
                          onTap: () {
                            ref.read(getUserDataProvider.notifier).logout();
                            context.go('/Login');
                          },
                          child: Container(
                            margin: const EdgeInsets.symmetric(horizontal: 24),
                            width: double.infinity,
                            height: 60,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [xColors.color1, xColors.color1],
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                              ),
                              borderRadius: BorderRadius.circular(30),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.orange.withOpacity(0.3),
                                  blurRadius: 10,
                                  offset: const Offset(0, 5),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.logout, color: Colors.white, size: 24),
                                SizedBox(width: 8),
                                Text(
                                  'Logout',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),
              );
            },
            error: (error, s) {
              return Center(child: Text(error.toString()));
            },
            loading: () {
              return Center(
                child: CircularProgressIndicator(strokeCap: StrokeCap.round, color: xColors.color1),
              );
            },
          ),
          // Content scrollable

          // Back button (ไม่ทับ gesture ด้านล่าง)
        ],
      ),
    );
  }
}

class StatItem extends StatelessWidget {
  final String order;
  final String label;
  final Color color;

  const StatItem({super.key, required this.order, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          order,
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color),
        ),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 14, color: Colors.black54)),
      ],
    );
  }
}

class MenuItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color iconColor;
  final VoidCallback onTap;

  const MenuItem({
    super.key,
    required this.icon,
    required this.label,
    required this.iconColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: iconColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: iconColor),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(label, style: const TextStyle(fontSize: 16, color: Colors.black87)),
            ),
            const Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: Color.fromARGB(109, 158, 158, 158),
            ),
          ],
        ),
      ),
    );
  }
}
