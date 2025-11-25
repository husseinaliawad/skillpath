import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:skillpath/models/user.dart';
import 'package:skillpath/services/auth_service.dart';
import 'package:skillpath/services/api_client.dart';
import 'package:skillpath/services/application_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class RegistrationScreen extends StatefulWidget {
  final bool isReApplication;
  final ContractorProfile? existingProfile;

  const RegistrationScreen({
    super.key,
    this.isReApplication = false,
    this.existingProfile,
  });

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _idController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  String? _profilePhotoPath;
  Uint8List? _profilePhotoBytes;
  final List<String> _documentPaths = [];
  final List<PlatformFile> _documentFiles = [];
  bool _isLoading = false;
  CertificationType? _selectedCertificationType;

  @override
  void initState() {
    super.initState();
    if (widget.isReApplication && widget.existingProfile != null) {
      _prefillExistingData();
    }
  }

  void _prefillExistingData() {
    final profile = widget.existingProfile!;
    _nameController.text = profile.name;
    _idController.text = profile.idNumber;
    _phoneController.text = profile.phone;
    _emailController.text = profile.email;
    _selectedCertificationType = profile.certificationType;
    _profilePhotoPath = profile.profilePhotoPath;
    _documentPaths.addAll(profile.documentPaths);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _idController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _pickProfilePhoto() async {
    try {
      if (kIsWeb) {
        final result = await FilePicker.platform.pickFiles(
          type: FileType.image,
          allowMultiple: false,
        );
        if (result != null && result.files.single.bytes != null) {
          final bytes = result.files.single.bytes!;
          final fileName = result.files.single.name;

          // Store file data for web compatibility
          await _storeFileData(fileName, bytes);

          setState(() {
            _profilePhotoBytes = bytes;
            _profilePhotoPath = fileName;
          });
        }
      } else {
        final picker = ImagePicker();
        final image = await picker.pickImage(source: ImageSource.gallery);
        if (image != null) {
          // For mobile, also store the file data in case we need to download later
          final bytes = await image.readAsBytes();
          await _storeFileData(image.path, bytes);

          setState(() => _profilePhotoPath = image.path);
        }
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error picking image: $e')),
      );
    }
  }

  Future<void> _pickDocuments() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
        allowMultiple: true,
      );

      if (result != null) {
        for (final file in result.files) {
          if (kIsWeb) {
            if (file.bytes != null) {
              // Store file data for web compatibility
              await _storeFileData(file.name, file.bytes!);

              _documentFiles.add(file);
              _documentPaths.add(file.name);
            }
          } else {
            if (file.path != null) {
              // For mobile, also store the file data in case we need to download later
              final fileData = File(file.path!);
              if (await fileData.exists()) {
                final bytes = await fileData.readAsBytes();
                await _storeFileData(file.path!, bytes);
              }

              _documentPaths.add(file.path!);
            }
          }
        }
        setState(() {});
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error picking documents: $e')),
      );
    }
  }

  Future<void> _storeFileData(String filePath, Uint8List bytes) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final fileKey =
          'file_data_${filePath.replaceAll('/', '_').replaceAll('\\', '_')}';
      final base64String = base64Encode(bytes);
      await prefs.setString(fileKey, base64String);
    } catch (e) {
      debugPrint('Error storing file data: $e');
    }
  }

  void _removeDocument(int index) {
    setState(() {
      _documentPaths.removeAt(index);
      if (kIsWeb && index < _documentFiles.length) {
        _documentFiles.removeAt(index);
      }
    });
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;

    if (_documentPaths.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please upload at least one document'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      if (widget.isReApplication) {
        await _handleReApplication();
      } else {
        await _handleNewRegistration();
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _handleNewRegistration() async {
    try {
      await AuthService().registerContractor(
        username: _usernameController.text.trim(),
        password: _passwordController.text,
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
      );

      await AuthService()
          .login(_usernameController.text.trim(), _passwordController.text);
      final userId = AuthService().currentUser!.id;
      final profile = ContractorProfile(
        id: userId,
        name: _nameController.text.trim(),
        idNumber: _idController.text.trim(),
        phone: _phoneController.text.trim(),
        email: _emailController.text.trim(),
        certificationType: _selectedCertificationType!,
        profilePhotoPath: _profilePhotoPath,
        documentPaths: _documentPaths,
        createdAt: DateTime.now(),
      );

      await ApplicationService().createApplication(profile);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
              'Registration successful! Your application has been submitted.'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context);
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.message),
          backgroundColor: Colors.red,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              'Registration failed: ${e is ApiException ? e.message : e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _handleReApplication() async {
    // For re-applications, we update the existing profile and reset the status
    final updatedProfile = widget.existingProfile!.copyWith(
      name: _nameController.text.trim(),
      idNumber: _idController.text.trim(),
      phone: _phoneController.text.trim(),
      email: _emailController.text.trim(),
      certificationType: _selectedCertificationType,
      profilePhotoPath: _profilePhotoPath,
      documentPaths: _documentPaths,
      status: ApplicationStatus.submitted,
      rejectionComment:
          null, // Clear previous rejection comment but keep it accessible
      sadadNumber: null, // Clear any previous SADAD number
      updatedAt: DateTime.now(),
    );

    await ApplicationService().resubmitApplication(updatedProfile);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
            'Re-application submitted successfully! Your application is now under review.'),
        backgroundColor: Colors.green,
      ),
    );
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          title: Text(widget.isReApplication
              ? 'Re-Apply as Contractor'
              : 'Register as Contractor'),
          backgroundColor: Colors.transparent,
        ),
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (widget.isReApplication &&
                        widget.existingProfile?.rejectionComment != null) ...[
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.red.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.red),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.info_outline,
                                    color: Colors.red[700]),
                                const SizedBox(width: 8),
                                const Text(
                                  'Previous Rejection Reason:',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              widget.existingProfile!.rejectionComment!,
                              style: TextStyle(color: Colors.red[700]),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                    Text(
                      'Personal Information',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: 'Full Name *',
                        border: OutlineInputBorder(),
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(
                            RegExp(r'[a-zA-Z\s]')),
                      ],
                      validator: (value) {
                        if (value?.trim().isEmpty == true) return 'Required';
                        if (RegExp(r'\d').hasMatch(value!))
                          return 'Full name cannot contain numbers';
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _idController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'ID Number *',
                        border: OutlineInputBorder(),
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                      ],
                      validator: (value) {
                        if (value?.trim().isEmpty == true) return 'Required';
                        if (!RegExp(r'^\d+$').hasMatch(value!))
                          return 'ID number must contain only numbers';
                        return null;
                      },
                      enabled: true,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        labelText: 'Phone Number *',
                        border: OutlineInputBorder(),
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                      ],
                      validator: (value) {
                        if (value?.trim().isEmpty == true) return 'Required';
                        if (!RegExp(r'^\d+$').hasMatch(value!))
                          return 'Phone number must contain only numbers';
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'Email Address *',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value?.trim().isEmpty == true) return 'Required';
                        if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$')
                            .hasMatch(value!)) {
                          return 'Invalid email format';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<CertificationType>(
                      value: _selectedCertificationType,
                      decoration: const InputDecoration(
                        labelText: 'Certification Type *',
                        border: OutlineInputBorder(),
                      ),
                      items: CertificationType.values.map((type) {
                        return DropdownMenuItem<CertificationType>(
                          value: type,
                          child: Text(type.displayName),
                        );
                      }).toList(),
                      onChanged: (CertificationType? value) {
                        setState(() => _selectedCertificationType = value);
                      },
                      validator: (value) => value == null
                          ? 'Please select a certification type'
                          : null,
                    ),
                    if (!widget.isReApplication) ...[
                      const SizedBox(height: 24),
                      Text(
                        'Account Credentials',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _usernameController,
                        decoration: const InputDecoration(
                          labelText: 'Username *',
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value?.trim().isEmpty == true) return 'Required';
                          if (value!.length < 3)
                            return 'Username must be at least 3 characters';
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _passwordController,
                        obscureText: true,
                        decoration: const InputDecoration(
                          labelText: 'Password *',
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value?.isEmpty == true) return 'Required';
                          if (value!.length < 6)
                            return 'Password must be at least 6 characters';
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _confirmPasswordController,
                        obscureText: true,
                        decoration: const InputDecoration(
                          labelText: 'Confirm Password *',
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value != _passwordController.text) {
                            return 'Passwords do not match';
                          }
                          return null;
                        },
                      ),
                    ],
                    const SizedBox(height: 24),
                    Text(
                      'Documents & Photo',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Upload your ID/iqama, and certification',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: _pickProfilePhoto,
                      icon: const Icon(Icons.photo),
                      label: Text(_profilePhotoPath == null
                          ? 'Upload Profile Photo (Optional)'
                          : 'Photo Selected'),
                    ),
                    if (_profilePhotoPath != null) ...[
                      const SizedBox(height: 8),
                      Container(
                        height: 100,
                        width: 100,
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: kIsWeb && _profilePhotoBytes != null
                              ? Image.memory(
                                  _profilePhotoBytes!,
                                  fit: BoxFit.cover,
                                )
                              : !kIsWeb
                                  ? Image.file(
                                      File(_profilePhotoPath!),
                                      fit: BoxFit.cover,
                                    )
                                  : const Icon(Icons.photo, size: 50),
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      onPressed: _pickDocuments,
                      icon: const Icon(Icons.attach_file),
                      label: const Text('Upload Documents (PDF only) *'),
                    ),
                    if (_documentPaths.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      ...List.generate(_documentPaths.length, (index) {
                        final fileName = kIsWeb
                            ? _documentPaths[index]
                            : _documentPaths[index].split('/').last;
                        return Card(
                          child: ListTile(
                            leading: const Icon(Icons.picture_as_pdf,
                                color: Colors.red),
                            title: Text(
                              fileName,
                              style: const TextStyle(fontSize: 14),
                            ),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete),
                              onPressed: () => _removeDocument(index),
                            ),
                          ),
                        );
                      }),
                    ],
                    const SizedBox(height: 32),
                    ElevatedButton(
                      onPressed: _isLoading ? null : _register,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(
                              widget.isReApplication ? 'Re-Apply' : 'Register'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ));
  }
}
