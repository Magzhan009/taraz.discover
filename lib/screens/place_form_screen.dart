import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/app_models.dart';
import '../services/firestore_service.dart';
import '../services/storage_service.dart';
import '../widgets/common_widgets.dart';

class PlaceFormScreen extends StatefulWidget {
  const PlaceFormScreen({super.key, this.existingPlace});

  final Place? existingPlace;

  @override
  State<PlaceFormScreen> createState() => _PlaceFormScreenState();
}

class _PlaceFormScreenState extends State<PlaceFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _addressController;
  late final TextEditingController _latitudeController;
  late final TextEditingController _longitudeController;

  String _category = 'history';
  XFile? _pickedImage;
  bool _saving = false;

  bool get isEditing => widget.existingPlace != null;

  @override
  void initState() {
    super.initState();
    final place = widget.existingPlace;
    _nameController = TextEditingController(text: place?.name ?? '');
    _descriptionController = TextEditingController(text: place?.description ?? '');
    _addressController = TextEditingController(text: place?.address ?? '');
    _latitudeController = TextEditingController(text: place?.latitude.toString() ?? '');
    _longitudeController = TextEditingController(text: place?.longitude.toString() ?? '');
    _category = place?.category ?? 'history';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _addressController.dispose();
    _latitudeController.dispose();
    _longitudeController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
    if (image != null) {
      setState(() => _pickedImage = image);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    if (!isEditing && _pickedImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please choose an image for the place.')),
      );
      return;
    }
    setState(() => _saving = true);
    try {
      String? imageUrl = widget.existingPlace?.imageUrl;
      if (_pickedImage != null) {
        imageUrl = await StorageService.instance.uploadFile(
          file: File(_pickedImage!.path),
          folder: 'places',
          fileName: '${DateTime.now().millisecondsSinceEpoch}.jpg',
        );
      }

      if (isEditing) {
        await FirestoreService.instance.updatePlace(
          placeId: widget.existingPlace!.id,
          name: _nameController.text.trim(),
          description: _descriptionController.text.trim(),
          category: _category,
          address: _addressController.text.trim(),
          imageUrl: imageUrl,
        );
      } else {
        await FirestoreService.instance.savePlace(
          name: _nameController.text.trim(),
          description: _descriptionController.text.trim(),
          category: _category,
          address: _addressController.text.trim(),
          latitude: double.parse(_latitudeController.text.trim()),
          longitude: double.parse(_longitudeController.text.trim()),
          imageUrl: imageUrl ?? '',
        );
      }

      if (mounted) {
        Navigator.of(context).pop();
      }
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString())),
      );
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? 'Edit Place' : 'Add Place')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_pickedImage != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Image.file(
                    File(_pickedImage!.path),
                    height: 180,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                )
              else
                AppNetworkImage(
                  imageUrl: widget.existingPlace?.imageUrl ?? '',
                  height: 180,
                  borderRadius: BorderRadius.circular(20),
                ),
              const SizedBox(height: 14),
              OutlinedButton(
                onPressed: _pickImage,
                child: const Text('Choose Image'),
              ),
              const SizedBox(height: 18),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Place Name'),
                validator: (value) => (value == null || value.trim().isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _descriptionController,
                minLines: 4,
                maxLines: 6,
                decoration: const InputDecoration(labelText: 'Description'),
                validator: (value) => (value == null || value.trim().isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                initialValue: _category,
                decoration: const InputDecoration(labelText: 'Category'),
                items: placeCategories
                    .where((category) => category != 'all')
                    .map(
                      (category) => DropdownMenuItem(
                        value: category,
                        child: Text(categoryLabel(category)),
                      ),
                    )
                    .toList(),
                onChanged: (value) => setState(() => _category = value ?? 'history'),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _addressController,
                decoration: const InputDecoration(labelText: 'Address'),
                validator: (value) => (value == null || value.trim().isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _latitudeController,
                decoration: const InputDecoration(labelText: 'Latitude'),
                keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                validator: (value) => double.tryParse(value ?? '') == null ? 'Enter a valid number' : null,
                enabled: !isEditing,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _longitudeController,
                decoration: const InputDecoration(labelText: 'Longitude'),
                keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                validator: (value) => double.tryParse(value ?? '') == null ? 'Enter a valid number' : null,
                enabled: !isEditing,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(strokeWidth: 2.2, color: Colors.white),
                      )
                    : Text(isEditing ? 'Save Changes' : 'Create Place'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
