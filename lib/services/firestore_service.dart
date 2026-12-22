
import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // PRODUCTS COLLECTION

  CollectionReference<Map<String, dynamic>> get _products =>
      _db.collection('products');

  Stream<List<Map<String, dynamic>>> streamProducts() {
    return _products.snapshots().map((snapshot) {
      return snapshot.docs.map((document) {
        return {
          ...document.data(),
          'id': document.id,
        };
      }).toList();
    });
  }

  
  Future<void> addProduct({
    required String name,
    required String category,
    required double price,
    required int stock,
  }) async {
    await _products.add({
      'name': name,
      'category': category,
      'price': price,
      'stock': stock,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    await _recordActivity(
      title: 'New product added',
      description: '$name was added to inventory.',
      category: 'Inventory',
    );
  }

  Future<void> updateProduct(
    String productId,
    Map<String, dynamic> data,
  ) async {
    await _products.doc(productId).update({
      ...data,
      'updatedAt': FieldValue.serverTimestamp(),
    });

    await _recordActivity(
      title: 'Product updated',
      description:
          '${data['name'] ?? productId} inventory details were updated.',
      category: 'Inventory',
    );
  }

  Future<void> deleteProduct(String productId) async {
    final snapshot = await _products.doc(productId).get();
    final productName = snapshot.data()?['name'] ?? productId;

    await _products.doc(productId).delete();

    await _recordActivity(
      title: 'Product deleted',
      description: '$productName was removed from inventory.',
      category: 'Inventory',
    );
  }


  // TICKETS COLLECTION

  CollectionReference<Map<String, dynamic>> get _tickets =>
      _db.collection('tickets');

  // Get tickets in real time
  Stream<List<Map<String, dynamic>>> streamTickets() {
    return _tickets.snapshots().map((snapshot) {
      return snapshot.docs.map((document) {
        return {
          ...document.data(),
          'id': document.id,
        };
      }).toList();
    });
  }

  // Add a new customer support ticket
  
 
  // ADD NEW TICKET
  Future<void> addTicket({
    required String name,
    required String email,
    required String subject,
    required String message,
  }) async {
    final ticket = await _tickets.add({
      'name': name,
      'email': email,
      'subject': subject,
      'message': message,
      'status': 'Pending',
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    await _recordActivity(
      title: 'New support ticket',
      description: 'Ticket ${ticket.id} submitted by $name.',
      category: 'Support',
    );
  }

  // UPDATE TICKET STATUS
  Future<void> updateTicketStatus({
    required String ticketId,
    required String status,
  }) async {
    const validStatuses = [
      'Pending',
      'In Progress',
      'Resolved',
    ];

    if (!validStatuses.contains(status)) {
      throw ArgumentError('Invalid ticket status');
    }

    await _tickets.doc(ticketId).update({
      'status': status,
      'updatedAt': FieldValue.serverTimestamp(),
    });

    await _recordActivity(
      title: 'Ticket status updated',
      description: 'Ticket $ticketId status changed to $status.',
      category: 'Support',
    );
  }

  // DELETE TICKET
  Future<void> deleteTicket(String ticketId) async {
    await _tickets.doc(ticketId).delete();

    await _recordActivity(
      title: 'Support ticket deleted',
      description: 'Ticket $ticketId was deleted.',
      category: 'Support',
    );
  }




  // FEEDBACK COLLECTION

  CollectionReference<Map<String, dynamic>> get _feedback =>
      _db.collection('feedback');

  // Get feedback in real time
  Stream<List<Map<String, dynamic>>> streamFeedback() {
    return _feedback.snapshots().map((snapshot) {
      return snapshot.docs.map((document) {
        return {
          ...document.data(),
          'id': document.id,
        };
      }).toList();
    });
  }

  // Add customer feedback
  
  
  // ADD CUSTOMER FEEDBACK
  Future<void> addFeedback({
    required String name,
    required String email,
    required int rating,
    required String message,
  }) async {
    if (rating < 1 || rating > 5) {
      throw ArgumentError('Rating must be between 1 and 5.');
    }

    await _feedback.add({
      'name': name.trim(),
      'email': email.trim(),
      'rating': rating,
      'message': message.trim(),
      'status': 'New',
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    await _recordActivity(
      title: 'New customer feedback',
      description: 'Feedback submitted by $name.',
      category: 'Feedback',
    );
  }

  // MARK FEEDBACK AS REVIEWED
  Future<void> markFeedbackReviewed(String feedbackId) async {
    await _feedback.doc(feedbackId).update({
      'status': 'Reviewed',
      'updatedAt': FieldValue.serverTimestamp(),
    });

    await _recordActivity(
      title: 'Feedback reviewed',
      description: 'Feedback $feedbackId was reviewed.',
      category: 'Feedback',
    );
  }

  // DELETE FEEDBACK
  Future<void> deleteFeedback(String feedbackId) async {
    await _feedback.doc(feedbackId).delete();

    await _recordActivity(
      title: 'Feedback deleted',
      description: 'Feedback $feedbackId was deleted.',
      category: 'Feedback',
    );
  }



  
  // ACTIVITY LOGS COLLECTION

  CollectionReference<Map<String, dynamic>> get _activityLogs =>
      _db.collection('activity_logs');

  // Stream all activities in descending date order
  Stream<List<Map<String, dynamic>>> streamActivities() {
    return _activityLogs
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((document) {
        return {
          ...document.data(),
          'id': document.id,
        };
      }).toList();
    });
  }

  // Save a new activity
  Future<void> addActivity({
    required String title,
    required String description,
    required String category,
  }) async {
    await _activityLogs.add({
      'title': title,
      'description': description,
      'category': category,
      'actor': 'Admin',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }


  // AUTOMATIC ACTIVITY LOGGER

  Future<void> _recordActivity({
    required String title,
    required String description,
    required String category,
  }) async {
    try {
      await addActivity(
        title: title,
        description: description,
        category: category,
      );
    } catch (_) {
      // Activity logging failure should not cancel
      // the main product, ticket or feedback operation.
    }
  }


  // CATEGORIES COLLECTION

  CollectionReference<Map<String, dynamic>> get _categories =>
      _db.collection('categories');

  // Get categories in real time
  Stream<List<Map<String, dynamic>>> streamCategories() {
    return _categories.snapshots().map((snapshot) {
      final result = snapshot.docs.map((document) {
        return {
          ...document.data(),
          'id': document.id,
        };
      }).toList();

      result.sort((a, b) =>
          (a['name'] ?? '').toString().compareTo(
            (b['name'] ?? '').toString(),
          ));

      return result;
    });
  }

  // Add new category
  Future<void> addCategory({
    required String name,
    required String description,
  }) async {
    final cleanName = name.trim();

    if (cleanName.isEmpty) {
      throw ArgumentError('Category name is required.');
    }

    final normalizedName = cleanName.toLowerCase();

    final existing = await _categories
        .where('normalizedName', isEqualTo: normalizedName)
        .limit(1)
        .get();

    if (existing.docs.isNotEmpty) {
      throw StateError('This category already exists.');
    }

    await _categories.add({
      'name': cleanName,
      'normalizedName': normalizedName,
      'description': description.trim(),
      'active': true,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    await _recordActivity(
      title: 'New category added',
      description: '$cleanName category was created.',
      category: 'Inventory',
    );
  }

  
Future<void> updateCategory({
  required String categoryId,
  required String name,
  required String description,
}) async {
  final cleanName = name.trim();

  if (cleanName.isEmpty) {
    throw ArgumentError('Category name is required.');
  }

  final categoryRef = _categories.doc(categoryId);

  // Get existing category
  final categorySnapshot = await categoryRef.get();

  if (!categorySnapshot.exists) {
    throw StateError('Category not found.');
  }

  final oldName =
      categorySnapshot.data()?['name']?.toString() ?? '';

  final normalizedName = cleanName.toLowerCase();

  // Prevent duplicate category names
  final existing = await _categories
      .where('normalizedName', isEqualTo: normalizedName)
      .get();

  final duplicate = existing.docs.any(
    (document) => document.id != categoryId,
  );

  if (duplicate) {
    throw StateError('This category already exists.');
  }

  // Find products using the old category name
  final linkedProducts = await _products
      .where('category', isEqualTo: oldName)
      .get();

  final products = linkedProducts.docs;

  // For up to 499 products, update category and products atomically
  if (products.length <= 499) {
    final batch = _db.batch();

    batch.update(categoryRef, {
      'name': cleanName,
      'normalizedName': normalizedName,
      'description': description.trim(),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    for (final product in products) {
      batch.update(product.reference, {
        'category': cleanName,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }

    await batch.commit();
  } else {
    // Handle larger inventories in batches
    await categoryRef.update({
      'name': cleanName,
      'normalizedName': normalizedName,
      'description': description.trim(),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    for (var i = 0; i < products.length; i += 450) {
      final end = (i + 450 < products.length)
          ? i + 450
          : products.length;

      final batch = _db.batch();

      for (final product in products.sublist(i, end)) {
        batch.update(product.reference, {
          'category': cleanName,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }

      await batch.commit();
    }
  }

  await _recordActivity(
    title: 'Category updated',
    description:
        '$oldName was renamed to $cleanName. '
        '${products.length} linked products were updated.',
    category: 'Inventory',
  );
}


  // Delete category only when no product uses it
  Future<void> deleteCategory(String categoryId) async {
    final categoryDocument =
        await _categories.doc(categoryId).get();

    if (!categoryDocument.exists) {
      throw StateError('Category not found.');
    }

    final categoryName =
        categoryDocument.data()?['name']?.toString() ?? '';

    final linkedProducts = await _products
        .where('category', isEqualTo: categoryName)
        .limit(1)
        .get();

    if (linkedProducts.docs.isNotEmpty) {
      throw StateError(
        'This category has products. Move those products first.',
      );
    }

    await _categories.doc(categoryId).delete();

    await _recordActivity(
      title: 'Category deleted',
      description: '$categoryName category was deleted.',
      category: 'Inventory',
    );
  }


}
