import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';

import '../models/app_models.dart';
import '../services/firestore_service.dart';

class ReviewFormScreen extends StatefulWidget {
  const ReviewFormScreen({
    super.key,
    required this.placeId,
    this.existingReview,
  });

  final String placeId;
  final Review? existingReview;

  @override
  State<ReviewFormScreen> createState() => _ReviewFormScreenState();
}

class _ReviewFormScreenState extends State<ReviewFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _commentController;
  double _rating = 4;
  bool _saving = false;

  bool get isEditing => widget.existingReview != null;

  @override
  void initState() {
    super.initState();
    _commentController = TextEditingController(text: widget.existingReview?.comment ?? '');
    _rating = widget.existingReview?.rating ?? 4;
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return;
    }
    setState(() => _saving = true);
    try {
      if (isEditing) {
        await FirestoreService.instance.updateReview(
          reviewId: widget.existingReview!.id,
          placeId: widget.placeId,
          rating: _rating,
          comment: _commentController.text.trim(),
        );
      } else {
        await FirestoreService.instance.addReview(
          placeId: widget.placeId,
          userId: user.uid,
          userName: user.displayName ?? user.email?.split('@').first ?? 'Traveler',
          rating: _rating,
          comment: _commentController.text.trim(),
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
      appBar: AppBar(title: Text(isEditing ? 'Edit Review' : 'Add Review')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Your rating',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              RatingBar.builder(
                initialRating: _rating,
                minRating: 1,
                allowHalfRating: true,
                itemCount: 5,
                itemBuilder: (context, index) =>
                    const Icon(Icons.star_rounded, color: Colors.amber),
                onRatingUpdate: (value) => _rating = value,
              ),
              const SizedBox(height: 22),
              TextFormField(
                controller: _commentController,
                minLines: 5,
                maxLines: 7,
                decoration: const InputDecoration(labelText: 'Comment'),
                validator: (value) => (value == null || value.trim().isEmpty) ? 'Please add a comment' : null,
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
                    : Text(isEditing ? 'Save Review' : 'Post Review'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
