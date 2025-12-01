import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../services/session_manager.dart';
import 'login_page.dart';
import 'anime_detail_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  String _username = '';
  String _displayName = '';
  int _gamePoints = 0;
  int _avatarIndex = -1; // -1 = pakai inisial

  // daftar avatar emoji bawaan
  final List<String> _avatarOptions = const [
    '😺',
    '😎',
    '🐉',
    '🎧',
    '🌸',
    '🔥',
    '🧙‍♂️',
    '🦊',
  ];

  @override
  void initState() {
    super.initState();
    _loadProfileData();
  }

  Future<void> _loadProfileData() async {
    final username = await SessionManager.getUsername() ?? '';
    final displayName =
        await SessionManager.getDisplayName() ?? username;
    final points = await SessionManager.getGamePoints();
    final avatarIndex = await SessionManager.getAvatarIndex();

    if (!mounted) return;
    setState(() {
      _username = username;
      _displayName = displayName;
      _gamePoints = points;
      _avatarIndex = avatarIndex;
    });
  }

  String _getRankFromPoints(int points) {
    if (points >= 100) return 'Anime Master';
    if (points >= 60) return 'Pro Otaku';
    if (points >= 30) return 'Anime Fan';
    if (points > 0) return 'Newbie Otaku';
    return 'Belum punya rank';
  }

  Future<void> _logout() async {
    await SessionManager.clearLogin();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  Future<void> _editDisplayName() async {
    final controller = TextEditingController(text: _displayName);

    final result = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Edit Profile'),
          content: TextField(
            controller: controller,
            decoration: const InputDecoration(
              labelText: 'Nama tampilan',
              hintText: 'Misal: Jihan, Otaku Keren, dll',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () {
                final newName = controller.text.trim();
                if (newName.isEmpty) {
                  Navigator.pop(context);
                  return;
                }
                Navigator.pop(context, newName);
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );

    if (result != null && result.isNotEmpty) {
      await SessionManager.setDisplayName(result);
      if (!mounted) return;
      setState(() {
        _displayName = result;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nama profil berhasil diubah')),
      );
    }
  }

  Future<void> _chooseAvatar() async {
    final result = await showDialog<int>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Pilih Avatar'),
          content: SizedBox(
            width: double.maxFinite,
            child: Wrap(
              spacing: 12,
              runSpacing: 12,
              children: List.generate(_avatarOptions.length, (index) {
                final emoji = _avatarOptions[index];
                final isSelected = index == _avatarIndex;
                return GestureDetector(
                  onTap: () => Navigator.pop(context, index),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isSelected
                            ? Theme.of(context).primaryColor
                            : Colors.grey.shade600,
                        width: isSelected ? 2 : 1,
                      ),
                    ),
                    child: Text(
                      emoji,
                      style: const TextStyle(fontSize: 28),
                    ),
                  ),
                );
              }),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
          ],
        );
      },
    );

    if (result != null) {
      await SessionManager.setAvatarIndex(result);
      if (!mounted) return;
      setState(() {
        _avatarIndex = result;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Avatar berhasil diganti')),
      );
    }
  }

  Future<void> _resetAvatar() async {
    await SessionManager.setAvatarIndex(-1);
    if (!mounted) return;
    setState(() {
      _avatarIndex = -1;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Avatar berhasil di-reset')),
    );
  }

  Future<void> _onAvatarTap() async {
    // bottom sheet: ganti avatar / reset avatar
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 8),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade700,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              const SizedBox(height: 8),
              ListTile(
                leading: const Icon(Icons.person),
                title: const Text('Ganti foto profil (avatar)'),
                onTap: () {
                  Navigator.pop(context);
                  _chooseAvatar();
                },
              ),
              ListTile(
                leading: const Icon(Icons.delete_outline),
                title: const Text('Hapus / reset foto profil'),
                onTap: () {
                  Navigator.pop(context);
                  _resetAvatar();
                },
              ),
              const SizedBox(height: 12),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final initials = _displayName.isNotEmpty
        ? _displayName.trim()[0].toUpperCase()
        : (_username.isNotEmpty
            ? _username.trim()[0].toUpperCase()
            : '?');

    final favoritesBox = Hive.box('anime_favorites');
    final rank = _getRankFromPoints(_gamePoints);

    // avatar text: pakai emoji kalau ada, kalau tidak pakai inisial
    final String avatarText = (_avatarIndex >= 0 &&
            _avatarIndex < _avatarOptions.length)
        ? _avatarOptions[_avatarIndex]
        : initials;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Profile',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 16),

              // Avatar + nama + tombol edit
              Center(
                child: Column(
                  children: [
                    GestureDetector(
                      onTap: _onAvatarTap,
                      child: CircleAvatar(
                        radius: 40,
                        backgroundColor: Colors.redAccent,
                        child: Text(
                          avatarText,
                          style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Klik foto profil untuk edit / reset',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey.shade400,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          _displayName.isEmpty
                              ? (_username.isEmpty
                                  ? 'Guest'
                                  : _username)
                              : _displayName,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 8),
                        InkWell(
                          onTap: _editDisplayName,
                          child: const Icon(
                            Icons.edit,
                            size: 18,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Game Points: $_gamePoints',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade300,
                      ),
                    ),
                    const SizedBox(height: 4),
                    // Rank dari poin
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF12141C),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: Colors.grey.shade700),
                      ),
                      child: Text(
                        'Rank: $rank',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Favorite Anime section
              const Text(
                'Favorite Anime',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),

              ValueListenableBuilder(
                valueListenable: favoritesBox.listenable(),
                builder: (context, Box box, _) {
                  if (box.values.isEmpty) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      child: Center(
                        child: Text(
                          'Belum ada anime favorit',
                          style: TextStyle(color: Colors.grey.shade400),
                        ),
                      ),
                    );
                  }

                  final keys = box.keys.toList();

                  return SizedBox(
                    height: 250,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: keys.length,
                      separatorBuilder: (_, __) =>
                          const SizedBox(width: 12),
                      itemBuilder: (context, index) {
                        final key = keys[index];
                        final value = box.get(key) as Map;
                        final String title =
                            value['title'] as String? ?? '';
                        final String imageUrl =
                            value['image_url'] as String? ?? '';
                        final double score =
                            (value['score'] as num?)?.toDouble() ?? 0.0;
                        final int episodes =
                            value['episodes'] as int? ?? 0;
                        final int malId =
                            value['mal_id'] as int? ?? 0;

                        return GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => AnimeDetailPage(
                                  malId: malId,
                                  initialTitle: title,
                                ),
                              ),
                            );
                          },
                          child: Container(
                            width: 150,
                            decoration: BoxDecoration(
                              color: const Color(0xFF12141C),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.stretch,
                              children: [
                                // Poster
                                ClipRRect(
                                  borderRadius:
                                      const BorderRadius.only(
                                    topLeft: Radius.circular(16),
                                    topRight: Radius.circular(16),
                                  ),
                                  child: imageUrl.isNotEmpty
                                      ? Image.network(
                                          imageUrl,
                                          height: 140,
                                          fit: BoxFit.cover,
                                          errorBuilder: (c, e, s) =>
                                              Container(
                                            height: 140,
                                            color:
                                                Colors.grey.shade800,
                                            child: const Icon(
                                              Icons
                                                  .image_not_supported,
                                            ),
                                          ),
                                        )
                                      : Container(
                                          height: 140,
                                          color:
                                              Colors.grey.shade800,
                                          child: const Icon(
                                            Icons
                                                .image_not_supported,
                                          ),
                                        ),
                                ),
                                Expanded(
                                  child: Padding(
                                    padding:
                                        const EdgeInsets.all(8.0),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          title,
                                          maxLines: 2,
                                          overflow:
                                              TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 13,
                                            fontWeight:
                                                FontWeight.w600,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          '⭐ ${score.toStringAsFixed(1)}',
                                          style: const TextStyle(
                                            fontSize: 11,
                                          ),
                                        ),
                                        Text(
                                          'Ep: $episodes',
                                          style: const TextStyle(
                                            fontSize: 11,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),

              const SizedBox(height: 24),

              // Tombol Logout
              SizedBox(
                height: 48,
                child: OutlinedButton(
                  onPressed: _logout,
                  child: const Text('Logout'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
