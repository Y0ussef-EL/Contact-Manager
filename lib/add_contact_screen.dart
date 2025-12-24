import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:uuid/uuid.dart';

class AddContactScreen extends StatefulWidget {
  const AddContactScreen({super.key});

  @override
  State<AddContactScreen> createState() => _AddContactScreenState();
}

class _AddContactScreenState extends State<AddContactScreen> {
  final _formKey = GlobalKey<FormState>();

  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _companyController = TextEditingController();
  final _postController = TextEditingController();
  final _addressController = TextEditingController();
  final _notesController = TextEditingController();

  bool _isSaving = false;

  Future<void> _saveContact() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    try {
      final user = FirebaseAuth.instance.currentUser;
      final contactId = const Uuid().v4();

      await FirebaseFirestore.instance
          .collection('users')
          .doc(user?.uid)
          .collection('contacts')
          .doc(contactId)
          .set({
            'id': contactId,
            'firstName': _firstNameController.text.trim(),
            'lastName': _lastNameController.text.trim(),
            'email': _emailController.text.trim(),
            'phone': _phoneController.text.trim(),
            'company': _companyController.text.trim(),
            'post': _postController.text.trim(),
            'address': _addressController.text.trim(),
            'notes': _notesController.text.trim(),
            'createdAt': DateTime.now(),
          });

      if (mounted) Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Erreur: $e")));
    } finally {
      setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Nouveau contact"),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _isSaving ? null : _saveContact,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Center(
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 50,
                      backgroundColor: Colors.blue.shade100,
                      child: const Icon(
                        Icons.camera_alt,
                        size: 40,
                        color: Colors.blue,
                      ),
                    ),
                    TextButton(
                      onPressed: () {},
                      child: const Text("Ajouter photo"),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              _buildTextField(_firstNameController, "Prénom *", Icons.person),
              _buildTextField(
                _lastNameController,
                "Nom *",
                Icons.person_outline,
              ),
              _buildTextField(
                _emailController,
                "Email *",
                Icons.email,
                keyboardType: TextInputType.emailAddress,
              ),
              _buildTextField(
                _phoneController,
                "Téléphone *",
                Icons.phone,
                keyboardType: TextInputType.phone,
              ),

              _buildTextField(_companyController, "Entreprise", Icons.business),
              _buildTextField(_postController, "Poste", Icons.work),
              _buildTextField(_addressController, "Adresse", Icons.location_on),
              _buildTextField(
                _notesController,
                "Notes",
                Icons.note,
                maxLines: 3,
              ),

              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _isSaving ? null : _saveContact,
                  icon: const Icon(Icons.save),
                  label: const Text("Créer le contact"),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label,
    IconData icon, {
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          border: const OutlineInputBorder(),
        ),
        validator: (value) =>
            (label.contains('*') && (value == null || value.isEmpty))
            ? "Ce champ est obligatoire"
            : null,
      ),
    );
  }
}
