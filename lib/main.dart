import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/services.dart';
import 'package:task_s/Userbot.dart';
import 'package:task_s/Usermodel.dart';


void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.grey,
      ),
      home: const SplashScreen(),
    );
  }
}

// Simple splash screen with centered GitHub icon
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // navigate to search after a short delay
    Future.delayed(const Duration(milliseconds: 900), () {
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const UserBot()),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        color: Colors.white,
        alignment: Alignment.center,
        child: SizedBox(
          width: 120,
          height: 120,
          child: Image.network(
            'https://github.githubassets.com/images/modules/logos_page/GitHub-Mark.png',
            fit: BoxFit.contain,
          ),
        ),
      ),
    );
  }
}

// Search screen with icon, rounded input and search button
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _controller = TextEditingController(text: 'Sailajabevara');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Container(
          color: Colors.white,
          width: double.infinity,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 10),
              SizedBox(
                width: 120,
                height: 120,
                child: Image.network(
                  'https://github.githubassets.com/images/modules/logos_page/GitHub-Mark.png',
                ),
              ),
              const SizedBox(height: 12),
              const Text('GitHub', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
              const SizedBox(height: 18),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 36.0),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(color: Colors.black54, width: 1.5),
                  ),
                  child: Row(
                    children: [
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: _controller,
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                            hintText: 'username',
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                  padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
                ),
                onPressed: () {
                  final username = _controller.text.trim();
                  if (username.isEmpty) return;
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => ProfileScreen(username: username)),
                  );
                },
                child: const Text('Search', style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Profile screen: fetches user and repos and displays UI similar to the attachment
class ProfileScreen extends StatefulWidget {
  final String username;
  const ProfileScreen({required this.username, super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool isLoading = true;
  UserModel? user;
  List<Map<String, dynamic>> repos = [];
  String? error;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      isLoading = true;
      error = null;
    });
    try {
      final userRes = await http.get(Uri.parse('https://api.github.com/users/${widget.username}'));
      if (userRes.statusCode != 200) throw Exception('User not found');
      user = UserModel.fromJson(jsonDecode(userRes.body));

      final reposRes = await http.get(Uri.parse('https://api.github.com/users/${widget.username}/repos'));
      if (reposRes.statusCode == 200) {
        final List<dynamic> json = jsonDecode(reposRes.body);
        repos = json.map((e) => Map<String, dynamic>.from(e as Map)).toList();
        // sort by created_at desc
        repos.sort((a, b) => (b['created_at'] ?? '').compareTo(a['created_at'] ?? ''));
      }
    } catch (e) {
      error = e.toString();
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  String _formatDate(String? date) {
    if (date == null) return '';
    try {
      final d = DateTime.parse(date);
      return '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
    } catch (_) {
      return date;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: Row(
          children: [
            if (user?.avatarUrl != null)
              CircleAvatar(backgroundImage: NetworkImage(user!.avatarUrl!), radius: 14),
            const SizedBox(width: 8),
            Flexible(child: Text(user?.login ?? widget.username)),
          ],
        ),
        actions: [
          IconButton(onPressed: () {}, icon: const Icon(Icons.add, color: Colors.white)),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : error != null
              ? Center(child: Text('Error: $error'))
              : RefreshIndicator(
                  onRefresh: _loadData,
                  child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                    children: [
                      Card(
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        child: Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CircleAvatar(
                                radius: 36,
                                backgroundImage: NetworkImage(user?.avatarUrl ?? ''),
                                backgroundColor: Colors.grey[200],
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(user?.name ?? user?.login ?? '', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                    const SizedBox(height: 6),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text('${user?.followers ?? 0}', style: const TextStyle(fontWeight: FontWeight.bold)),
                                              const Text('Followers'),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text('${user?.following ?? 0}', style: const TextStyle(fontWeight: FontWeight.bold)),
                                              const Text('Following'),
                                            ],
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
                      const SizedBox(height: 8),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6.0),
                        child: Row(
                          children: [
                            const Text('Repositories', style: TextStyle(fontWeight: FontWeight.w600)),
                            const SizedBox(width: 8),
                            CircleAvatar(radius: 12, backgroundColor: const Color.fromARGB(255, 235, 244, 54), child: Text('${repos.length}', style: const TextStyle(color: Colors.white, fontSize: 12))),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      // repos list
                      ...repos.map((r) {
                        final name = r['name'] ?? '';
                        final created = _formatDate(r['created_at']);
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6.0),
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.black,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                              title: Text(name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                              subtitle: Text(created, style: const TextStyle(color: Colors.white70)),
                              trailing: IconButton(
                                icon: const Icon(Icons.copy, color: Colors.white),
                                onPressed: () async {
                                  await Clipboard.setData(ClipboardData(text: name));
                                  if (mounted) {
                                    // ignore: use_build_context_synchronously
                                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Copied repo name')));
                                  }
                                },
                              ),
                            ),
                          ),
                        );
                      }),
                      const SizedBox(height: 36),
                    ],
                  ),
               ),
);
}
}
