import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:myapp/models/user_model.dart';
import 'dart:developer' as developer; // Import for structured logging

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Generic method to get a document
  Future<DocumentSnapshot> getDocument(
    String collectionPath,
    String docId,
  ) async {
    return await _db.collection(collectionPath).doc(docId).get();
  }

  // Generic method to set a document (create or merge update)
  Future<void> setDocument(
    String collectionPath,
    String docId,
    Map<String, dynamic> data,
  ) async {
    await _db
        .collection(collectionPath)
        .doc(docId)
        .set(data, SetOptions(merge: true));
  }

  // Generic method to add a document
  Future<DocumentReference> addDocument(
    String collectionPath,
    Map<String, dynamic> data,
  ) async {
    return await _db.collection(collectionPath).add(data);
  }

  // Generic method to update a document
  Future<void> updateDocument(
    String collectionPath,
    String docId,
    Map<String, dynamic> data,
  ) async {
    await _db.collection(collectionPath).doc(docId).update(data);
  }

  // Generic method to delete a document
  Future<void> deleteDocument(String collectionPath, String docId) async {
    await _db.collection(collectionPath).doc(docId).delete();
  }

  // Generic method to get a collection stream
  Stream<QuerySnapshot> getCollectionStream(String collectionPath) {
    return _db.collection(collectionPath).snapshots();
  }

  // Generic method to get a collection with optional queries
  Future<QuerySnapshot> getCollection(
    String collectionPath, {
    List<QueryFunction>? queries,
  }) async {
    Query query = _db.collection(collectionPath);
    if (queries != null) {
      for (var q in queries) {
        query = q(query);
      }
    }
    return await query.get();
  }

  // --- User Profile Specific Methods ---

  Future<UserProfile?> getUserProfile(String uid) async {
    try {
      DocumentSnapshot doc = await _db.collection('users').doc(uid).get();
      if (doc.exists) {
        return UserProfile.fromFirestore(doc);
      }
    } catch (e, s) {
      developer.log(
        'Error fetching user profile',
        name: 'FirestoreService',
        error: e,
        stackTrace: s,
      );
    }
    return null;
  }

  Future<void> updateUserProfile(UserProfile userProfile) async {
    try {
      await _db
          .collection('users')
          .doc(userProfile.uid)
          .set(
            userProfile.toFirestore(),
            SetOptions(
              merge: true,
            ), // Use merge to update existing fields and add new ones
          );
    } catch (e, s) {
      developer.log(
        'Error updating user profile',
        name: 'FirestoreService',
        error: e,
        stackTrace: s,
      );
      rethrow; // Rethrow to handle in UI
    }
  }

  // Method to check if user profile is complete
  Future<bool> isUserProfileComplete(String uid) async {
    try {
      final userProfile = await getUserProfile(uid);
      return userProfile?.profileCompleted ==
          true; // Assuming UserProfile has a profileCompleted field
    } catch (e, s) {
      developer.log(
        'Error checking user profile completion',
        name: 'FirestoreService',
        error: e,
        stackTrace: s,
      );
      return false;
    }
  }

  // Method to deduct contact credits
  Future<void> deductContactCredit(String uid) async {
    try {
      await _db.collection('users').doc(uid).update({
        'contactCredits': FieldValue.increment(-1),
      });
    } catch (e, s) {
      developer.log(
        'Error deducting contact credit',
        name: 'FirestoreService',
        error: e,
        stackTrace: s,
      );
      rethrow;
    }
  }
}

typedef QueryFunction = Query Function(Query query);
