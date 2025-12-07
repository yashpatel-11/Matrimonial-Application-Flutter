import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:metrimonail/pages/db_helper.dart';
import 'dart:io';

class EditProfilePage extends StatefulWidget {
  final Map<String, dynamic> user;

  const EditProfilePage({super.key, required this.user});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _firstname;
  late final TextEditingController _lastname;
  late final TextEditingController _mobile;
  late final TextEditingController _dob;
  late final TextEditingController _height;
  late final TextEditingController _weight;
  late final TextEditingController _profession;
  late final TextEditingController _nationality;

  String? _gender;
  String? _maritalStatus;
  bool _saving = false;
  String? _photoPath;

  @override
  void initState() {
    super.initState();
    _firstname = TextEditingController(text: widget.user['firstname'] ?? '');
    _lastname = TextEditingController(text: widget.user['lastname'] ?? '');
    _mobile = TextEditingController(text: widget.user['mobile'] ?? '');
    _dob = TextEditingController(text: widget.user['dob'] ?? '');
    _height = TextEditingController(text: widget.user['height'] ?? '');
    _weight = TextEditingController(text: widget.user['weight'] ?? '');
    _profession = TextEditingController(text: widget.user['profession'] ?? '');
    _nationality = TextEditingController(text: widget.user['nationality'] ?? '');
    _gender = widget.user['gender'] as String?;
    _maritalStatus = widget.user['maritalStatus'] as String?;
    _photoPath = (widget.user['photoPath'] ?? '') as String?;
  }

  @override
  void dispose() {
    _firstname.dispose();
    _lastname.dispose();
    _mobile.dispose();
    _dob.dispose();
    _height.dispose();
    _weight.dispose();
    _profession.dispose();
    _nationality.dispose();
    super.dispose();
  }

  InputDecoration _dec(String label, IconData icon) {
    return InputDecoration(
      prefixIcon: Icon(icon),
      labelText: label,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final db = DBHelper();
      final updated = {
        'id': widget.user['id'],
        'firstname': _firstname.text.trim(),
        'lastname': _lastname.text.trim(),
        'mobile': _mobile.text.trim(),
        'gender': _gender,
        'dob': _dob.text.trim(),
        'height': _height.text.trim(),
        'weight': _weight.text.trim(),
        'nationality': _nationality.text.trim(),
        'maritalStatus': _maritalStatus,
        'profession': _profession.text.trim(),
        // Do not change password here
        'password': widget.user['password'],
        'photoPath': _photoPath,
      };
      await db.updateUser(updated);
      final verify = await db.getUserById(updated['id'] as int);
      // ignore: avoid_print
      print('[EditProfile] Verified row: $verify');
      if (!mounted) return;
      Navigator.pop(context, updated);
    } catch (e) {
      if (!mounted) return;
      final msg = e.toString().toLowerCase().contains('unique')
          ? 'Mobile already exists'
          : 'Failed to save changes';
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Edit Profile', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Center(
                child: CircleAvatar(
                  radius: 60,
                  backgroundImage: const AssetImage('assets/profile_placeholder.png'),
                ),
              ),
              const SizedBox(height: 16),
              const SizedBox(height: 16),
              Row(children: [
                Expanded(child: TextFormField(controller: _firstname, decoration: _dec('First name', Icons.person), validator: (v)=> v!.isEmpty? 'Required': null,)),
                const SizedBox(width: 12),
                Expanded(child: TextFormField(controller: _lastname, decoration: _dec('Last name', Icons.person_outline), validator: (v)=> v!.isEmpty? 'Required': null,)),
              ]),
              const SizedBox(height: 12),
              TextFormField(controller: _mobile, decoration: _dec('Mobile', Icons.phone), keyboardType: TextInputType.phone, validator: (v)=> v!=null && v.length>=10? null: 'Enter valid mobile'),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _gender,
                decoration: _dec('Gender', Icons.people),
                items: const ['Male','Female','Other'].map((g)=> DropdownMenuItem(value:g, child: Text(g))).toList(),
                onChanged: (v)=> setState(()=> _gender = v),
                validator: (v)=> v==null? 'Select gender': null,
              ),
              const SizedBox(height: 12),
              TextFormField(controller: _dob, decoration: _dec('DOB (DD/MM/YYYY)', Icons.cake), validator: (v)=> v!.isEmpty? 'Required': null),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(child: TextFormField(controller: _height, decoration: _dec('Height (cm)', Icons.height), keyboardType: TextInputType.number, validator: (v)=> v!.isEmpty? 'Required': null)),
                const SizedBox(width: 12),
                Expanded(child: TextFormField(controller: _weight, decoration: _dec('Weight (kg)', Icons.monitor_weight), keyboardType: TextInputType.number, validator: (v)=> v!.isEmpty? 'Required': null)),
              ]),
              const SizedBox(height: 12),
              TextFormField(controller: _nationality, decoration: _dec('Nationality', Icons.flag_outlined), validator: (v)=> v!.isEmpty? 'Required': null),
              const SizedBox(height: 12),
              TextFormField(controller: _profession, decoration: _dec('Profession', Icons.work_outline), validator: (v)=> v!.isEmpty? 'Required': null),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _maritalStatus,
                decoration: _dec('Marital Status', Icons.family_restroom),
                items: const ['Single','Married','Divorced','Widowed'].map((m)=> DropdownMenuItem(value:m, child: Text(m))).toList(),
                onChanged: (v)=> setState(()=> _maritalStatus = v),
                validator: (v)=> v==null? 'Select marital status': null,
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _saving? null: _save,
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.black, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 14)),
                  child: _saving? const SizedBox(height:20,width:20,child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) : Text('Save Changes', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


