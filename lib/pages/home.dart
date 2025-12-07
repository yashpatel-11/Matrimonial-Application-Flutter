import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'login.dart';
import 'package:metrimonail/pages/edit_profile.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:metrimonail/pages/db_helper.dart';
import 'dart:io';

class MyHome extends StatefulWidget {
  final Map<String, dynamic> user;

  const MyHome({super.key, required this.user});

  @override
  State<MyHome> createState() => _MyHomeState();
}

class _MyHomeState extends State<MyHome> {
  int _selectedIndex = 0;

  List<Map<String, String>> likedProfiles = [];
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = "";

  final List<Map<String, String>> allProfiles = [
    {"name": "Future", "age": "41", "city": "USA", "image": "assets/future.jpg"},
    // {"name": "Yaxh", "age": "19", "city": "California", "image": "assets/yaxh.jpg"},
    // {"name": "Playboi", "age": "30", "city": "Atlanta", "image": "assets/KingVamp.jpeg"},
    // {"name": "Ken", "age": "25", "city": "Atlanta", "image": "assets/Ken.jpeg"},
    {"name": "Abel", "age": "35", "city": "Canada", "image": "assets/abel.jpg"},
    {"name": "Tyler", "age": "34", "city": "USA", "image": "assets/Tyler.jpg"},
    {"name": "Lewis", "age": "40", "city": "UK", "image": "assets/lewis.jpg"},


  ];

  Map<String, String> currentUser = {
    "name": "Guest",
    "email": "",
    "age": "",
    "city": "",
    "bio": "",
    "image": "assets/profile_placeholder.png"
  };

  @override
  void initState() {
    super.initState();
    currentUser["name"] = widget.user["firstname"] ?? "";
    // optional fields if you later add to DB
    currentUser["email"] = widget.user["mobile"] ?? "";
    _searchController.addListener(() {
      final q = _searchController.text.trim().toLowerCase();
      if (q != _searchQuery) {
        setState(() {
          _searchQuery = q;
        });
      }
    });
    _loadLikes();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool isProfileLiked(String name) {
    return likedProfiles.any((profile) => profile["name"] == name);
  }

  Future<void> _loadLikes() async {
    final userId = (widget.user['id'] ?? 0) as int;
    if (userId == 0) return;
    final db = DBHelper();
    final fromDb = await db.getLikes(userId);
    if (!mounted) return;
    setState(() {
      likedProfiles = fromDb;
    });
  }

  Future<void> toggleLike(String name, String age, String city, String imagePath) async {
    final userId = (widget.user['id'] ?? 0) as int;
    final db = DBHelper();
    final profile = {"name": name, "age": age, "city": city, "image": imagePath};
    if (isProfileLiked(name)) {
      await db.removeLike(userId: userId, name: name);
      if (!mounted) return;
      setState(() {
        likedProfiles.removeWhere((p) => p["name"] == name);
      });
    } else {
      await db.addLike(userId: userId, profile: profile);
      if (!mounted) return;
      setState(() {
        likedProfiles.add(profile);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.black),
        title: Text(
          'Welcome, ${currentUser["name"] ?? ""}',
          style: GoogleFonts.poppins(
            color: Colors.black,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      drawer: _buildDrawer(),
      body: _selectedIndex == 0
          ? _buildHomeContent()
          : _selectedIndex == 1
          ? _buildMatchesContent()
          : _buildProfileContent(),
      bottomNavigationBar: _buildBottomNavBar(),
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          UserAccountsDrawerHeader(
            decoration: const BoxDecoration(color: Colors.black),
            accountName: Text(
              currentUser["name"] ?? "",
              style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            accountEmail: Text(
              currentUser["email"] ?? "",
              style: GoogleFonts.poppins(fontSize: 14),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            currentAccountPicture: CircleAvatar(
              backgroundImage: AssetImage(currentUser["image"]!),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.person_outline),
            title: Text('Profile', style: GoogleFonts.poppins()),
            onTap: () {
              Navigator.pop(context);
              setState(() {
                _selectedIndex = 2;
              });
            },
          ),
          ListTile(
            leading: const Icon(Icons.settings_outlined),
            title: Text('Settings', style: GoogleFonts.poppins()),
            onTap: () {
              Navigator.pop(context);
            },
          ),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: Text(
              'Logout',
              style: GoogleFonts.poppins(color: Colors.red),
            ),
            onTap: () {
              Navigator.pop(context);
              _logout();
            },
          ),
        ],
      ),
    );
  }

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('session_user_id');
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => const MyLogin(),
      ),
    );
  }

  Widget _buildHomeContent() {
    final List<Map<String, String>> visibleProfiles = _searchQuery.isEmpty
        ? allProfiles
        : allProfiles
            .where((p) => (p["name"] ?? "").toLowerCase().contains(_searchQuery))
            .toList();

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _searchController,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchQuery.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                        },
                      ),
                hintText: "Search profiles by name",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 12),
            if (visibleProfiles.isEmpty)
              const Expanded(
                child: Center(child: Text("No profiles found")),
              )
            else
              Expanded(
                child: GridView.builder(
                  physics: const BouncingScrollPhysics(),
                  itemCount: visibleProfiles.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: 0.70,
                  ),
                  itemBuilder: (context, index) {
                    final profile = visibleProfiles[index];
                    return _buildUserCard(profile["name"]!, profile["age"]!,
                        profile["city"]!, profile["image"]!);
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildMatchesContent() {
    return likedProfiles.isEmpty
        ? const Center(child: Text("No liked profiles yet"))
        : ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: likedProfiles.length,
      itemBuilder: (context, index) {
        final profile = likedProfiles[index];
        return Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          child: ListTile(
            leading: CircleAvatar(
              backgroundImage: AssetImage(profile["image"]!),
            ),
            title: Text(
              profile["name"] ?? "",
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            subtitle: Text(
              "${profile["age"]} yrs • ${profile["city"]}",
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: () async {
                final removed = likedProfiles[index];
                setState(() {
                  likedProfiles.removeAt(index);
                });
                final userId = (widget.user['id'] ?? 0) as int;
                final db = DBHelper();
                await db.removeLike(userId: userId, name: removed['name'] ?? "");
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildProfileContent() {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: CircleAvatar(
                radius: 50,
                backgroundImage: AssetImage(currentUser["image"]!),
              ),
            ),
            const SizedBox(height: 20),
            Center(
              child: Text(
                currentUser["name"] ?? "",
                style: GoogleFonts.poppins(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Center(
              child: Text(
                currentUser["email"] ?? "",
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
              ),
            ),
            const SizedBox(height: 20),
            _buildProfileDetail("Gender", widget.user["gender"] ?? ""),
            _buildProfileDetail("DOB", widget.user["dob"] ?? ""),
            _buildProfileDetail("Height", widget.user["height"] ?? ""),
            _buildProfileDetail("Weight", widget.user["weight"] ?? ""),
            _buildProfileDetail("Nationality", widget.user["nationality"] ?? ""),
            _buildProfileDetail("Marital Status", widget.user["maritalStatus"] ?? ""),
            _buildProfileDetail("Profession", widget.user["profession"] ?? ""),
            const SizedBox(height: 16),
            Center(
              child: ElevatedButton.icon(
                onPressed: () async {
                  final updated = await Navigator.push<Map<String, dynamic>?>(
                    context,
                    MaterialPageRoute(
                      builder: (_) => EditProfilePage(user: Map<String, dynamic>.from(widget.user)),
                    ),
                  );
                  if (updated != null) {
                    setState(() {
                      widget.user.addAll(updated);
                      currentUser["name"] = widget.user["firstname"] ?? currentUser["name"]!;
                      currentUser["email"] = widget.user["mobile"] ?? currentUser["email"]!;
                    });
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                icon: const Icon(Icons.edit),
                label: const Text("Edit Profile"),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileDetail(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Text(
            "$title: ",
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w600,
              fontSize: 16,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: GoogleFonts.poppins(fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserCard(
      String name, String age, String city, String imagePath) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      elevation: 2,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.asset(
                imagePath,
                fit: BoxFit.cover,
                width: double.infinity,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            name,
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          ),
          Text(
            "$age yrs • $city",
          style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[600]),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          ),
          IconButton(
            icon: Icon(
              isProfileLiked(name) ? Icons.favorite : Icons.favorite_border,
              color: isProfileLiked(name) ? Colors.red : Colors.grey,
            ),
            onPressed: () => toggleLike(name, age, city, imagePath),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
            iconSize: 20,
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNavBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildNavItem(Icons.home, "Home", 0),
            _buildNavItem(Icons.favorite_outline, "Matches", 1),
            _buildNavItem(Icons.person_outline, "Profile", 2),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, int index) {
    final isSelected = _selectedIndex == index;

    return InkWell(
      onTap: () {
        setState(() {
          _selectedIndex = index;
        });
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isSelected ? Colors.black : Colors.grey[300],
            ),
            child: Icon(
              icon,
              color: isSelected ? Colors.white : Colors.grey[700],
              size: 24,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              color: isSelected ? Colors.black : Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }
}
