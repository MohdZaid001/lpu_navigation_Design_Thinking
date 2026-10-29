import 'package:flutter/material.dart';
import 'package:lpu_navigator/screens/editor_screen.dart';
import 'package:lpu_navigator/services/campus_repository.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key, required this.repository});

  final CampusRepository repository;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Account')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Container(
                          width: 54,
                          height: 54,
                          decoration: BoxDecoration(
                            color: const Color(0xFFEAF0FF),
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.08),
                                blurRadius: 10,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.explore_rounded,
                            size: 32,
                            color: Color(0xFF2563EB),
                          ),
                        ),
            title: const Text('Hey, Explorer!'),
            subtitle: const Text('Find your campus, your way.'),
          ),

          const SizedBox(height: 20),

          const _Heading('Feedback & Support'),

          _AccountTile(
            icon: Icons.feedback_outlined,
            title: 'Send Feedback',
            onTap: () {},
          ),
          _AccountTile(
            icon: Icons.bug_report_outlined,
            title: 'Report an Issue',
            onTap: () {},
          ),

          // const SizedBox(height: 24),

          // const _Heading('Campus'),

          // _AccountTile(
          //   icon: Icons.edit_location_alt_outlined,
          //   title: 'Campus Editor',
          //   onTap: () {
          //     Navigator.push(
          //       context,
          //       MaterialPageRoute(
          //         builder: (_) => EditorScreen(repository: repository),
          //       ),
          //     );
          //   },
          // ),

          const SizedBox(height: 24),

          const _Heading('About'),

          _AccountTile(
            icon: Icons.info_outline,
            title: 'About LPU Navigator',
            onTap: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('LPU Navigator'),
                  content: const Text(
                    'This app is design to help students and visitors navigate the campus with ease. '
                    'Find buildings and explore the campus '
                    'with LPU Navigator.',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      child: const Text('OK'),
                    ),
                  ],
                ),
              );
            },
          ),

          const SizedBox(height: 32),

          const Center(
            child: Text(
              'Made for the campus community',
              style: TextStyle(color: Colors.grey),
            ),
          ),
        ],
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium
            ?.copyWith(fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _AccountTile extends StatelessWidget {
  const _AccountTile({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
      leading: Icon(icon),
      title: Text(title),
      trailing: const Icon(Icons.chevron_right, size: 20),
      onTap: onTap,
    );
  }
}
