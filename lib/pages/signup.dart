import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:metrimonail/pages/db_helper.dart';
import 'login.dart';

class MySignUp extends StatefulWidget {
  const MySignUp({super.key});

  @override
  State<MySignUp> createState() => _MySignUpState();
}

class _MySignUpState extends State<MySignUp> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  final TextEditingController _firstnameController = TextEditingController();
  final TextEditingController _lastnameController = TextEditingController();
  final TextEditingController _mobileController = TextEditingController();
  final TextEditingController _dobController = TextEditingController();
  final TextEditingController _heightController = TextEditingController();
  final TextEditingController _weightController = TextEditingController();
  final TextEditingController _professionController = TextEditingController();
  final TextEditingController _nationalityController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();

  String? _gender;
  String? _maritalStatus;
  bool _isSubmitting = false;

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    try {
      final db = DBHelper();
      await db.insertUser({
        "firstname": _firstnameController.text.trim(),
        "lastname": _lastnameController.text.trim(),
        "mobile": _mobileController.text.trim(),
        "gender": _gender,
        "dob": _dobController.text.trim(),
        "height": _heightController.text.trim(),
        "weight": _weightController.text.trim(),
        "nationality": _nationalityController.text.trim(),
        "maritalStatus": _maritalStatus,
        "profession": _professionController.text.trim(),
        "password": _passwordController.text.trim(),
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Account created successfully!")),
      );
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const MyLogin()),
      );
    } catch (e) {
      String message = "Something went wrong. Please try again.";
      final errorText = e.toString().toLowerCase();
      if (errorText.contains("unique") && errorText.contains("mobile")) {
        message = "Mobile number already registered";
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      prefixIcon: Icon(icon, color: Colors.black87),
      labelText: label,
      labelStyle: GoogleFonts.poppins(),
      filled: true,
      fillColor: Colors.grey[100],
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Text(
                "Create Account",
                style: GoogleFonts.poppins(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 30),

              // First Name
              TextFormField(
                controller: _firstnameController,
                decoration: _inputDecoration("First Name", Icons.person),
                validator: (value) =>
                value!.isEmpty ? "Enter first name" : null,
              ),
              const SizedBox(height: 16),

              // Last Name
              TextFormField(
                controller: _lastnameController,
                decoration: _inputDecoration("Last Name", Icons.person_outline),
                validator: (value) =>
                value!.isEmpty ? "Enter last name" : null,
              ),
              const SizedBox(height: 16),

              // Mobile
              TextFormField(
                controller: _mobileController,
                decoration: _inputDecoration("Mobile Number", Icons.phone),
                keyboardType: TextInputType.phone,
                validator: (value) =>
                value!.length < 10 ? "Enter valid mobile number" : null,
              ),
              const SizedBox(height: 16),

              // Gender Dropdown
              DropdownButtonFormField<String>(
                value: _gender,
                decoration: _inputDecoration("Gender", Icons.people),
                items: ["Male", "Female", "Other"]
                    .map((g) => DropdownMenuItem(
                  value: g,
                  child: Text(g, style: GoogleFonts.poppins()),
                ))
                    .toList(),
                onChanged: (val) => setState(() => _gender = val),
                validator: (val) => val == null ? "Select gender" : null,
              ),
              const SizedBox(height: 16),

              // DOB
              TextFormField(
                controller: _dobController,
                decoration:
                _inputDecoration("Date of Birth (DD/MM/YYYY)", Icons.cake),
                validator: (value) =>
                value!.isEmpty ? "Enter date of birth" : null,
              ),
              const SizedBox(height: 16),

              // Height
              TextFormField(
                controller: _heightController,
                decoration: _inputDecoration("Height (cm)", Icons.height),
                keyboardType: TextInputType.number,
                validator: (value) =>
                value!.isEmpty ? "Enter height" : null,
              ),
              const SizedBox(height: 16),

              // Weight
              TextFormField(
                controller: _weightController,
                decoration: _inputDecoration("Weight (kg)", Icons.monitor_weight),
                keyboardType: TextInputType.number,
                validator: (value) =>
                value!.isEmpty ? "Enter weight" : null,
              ),
              const SizedBox(height: 16),

              // Nationality
              TextFormField(
                controller: _nationalityController,
                decoration:
                _inputDecoration("Nationality", Icons.flag_outlined),
                validator: (value) =>
                value!.isEmpty ? "Enter nationality" : null,
              ),
              const SizedBox(height: 16),

              // Profession
              TextFormField(
                controller: _professionController,
                decoration: _inputDecoration("Profession", Icons.work_outline),
                validator: (value) => value!.isEmpty ? "Enter profession" : null,
              ),
              const SizedBox(height: 16),

              // Password
              TextFormField(
                controller: _passwordController,
                obscureText: true,
                decoration: _inputDecoration("Password", Icons.lock),
                validator: (value) {
                  if (value == null || value.isEmpty) return "Enter password";
                  if (value.length < 6) return "Password must be at least 6 characters";
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Confirm Password
              TextFormField(
                controller: _confirmPasswordController,
                obscureText: true,
                decoration: _inputDecoration("Confirm Password", Icons.lock_outline),
                validator: (value) {
                  if (value == null || value.isEmpty) return "Confirm your password";
                  if (value != _passwordController.text) return "Passwords do not match";
                  return null;
                },
              ),
              const SizedBox(height: 30),

              // Marital Status
              DropdownButtonFormField<String>(
                value: _maritalStatus,
                decoration:
                _inputDecoration("Marital Status", Icons.family_restroom),
                items: ["Single", "Married", "Divorced", "Widowed"]
                    .map((m) => DropdownMenuItem(
                  value: m,
                  child: Text(m, style: GoogleFonts.poppins()),
                ))
                    .toList(),
                onChanged: (val) => setState(() => _maritalStatus = val),
                validator: (val) => val == null ? "Select marital status" : null,
              ),
              // Submit Button
              ElevatedButton(
                onPressed: _isSubmitting ? null : _submitForm,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  foregroundColor: Colors.white,
                  padding:
                  const EdgeInsets.symmetric(horizontal: 40, vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isSubmitting
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                      )
                    : Text(
                        "Sign Up",
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
              ),
              const SizedBox(height: 20),

              // Already have account
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "Already have an account? ",
                    style: GoogleFonts.poppins(),
                  ),
                  GestureDetector(
                    onTap: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const MyLogin(),
                        ),
                      );
                    },
                    child: Text(
                      "Login",
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

