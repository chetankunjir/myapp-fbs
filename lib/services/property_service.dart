import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:myapp/models/plot.dart';
import 'package:myapp/models/jv_property.dart';

class PropertyService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  // Upload multiple images to Firebase Storage
  Future<List<String>> uploadImages(
    List<File> images,
    String propertyId,
    String folder,
  ) async {
    List<String> imageUrls = [];
    for (File imageFile in images) {
      String fileName =
          '${propertyId}_${DateTime.now().millisecondsSinceEpoch}.jpg';
      Reference storageRef = _storage.ref().child(
        '$folder/$propertyId/$fileName',
      );
      UploadTask uploadTask = storageRef.putFile(imageFile);
      TaskSnapshot snapshot = await uploadTask;
      String downloadUrl = await snapshot.ref.getDownloadURL();
      imageUrls.add(downloadUrl);
    }
    return imageUrls;
  }

  // Upload a single PDF file to Firebase Storage
  Future<String?> uploadPdf(
    File pdfFile,
    String propertyId,
    String folder,
  ) async {
    String fileName =
        '${propertyId}_${DateTime.now().millisecondsSinceEpoch}.pdf';
    Reference storageRef = _storage.ref().child(
      '$folder/$propertyId/$fileName',
    );
    UploadTask uploadTask = storageRef.putFile(pdfFile);
    TaskSnapshot snapshot = await uploadTask;
    String downloadUrl = await snapshot.ref.getDownloadURL();
    return downloadUrl;
  }

  // Upload a Plot property to Firestore
  Future<void> uploadPlotProperty(Plot plot) async {
    await _firestore.collection('plots').doc(plot.id).set(plot.toFirestore());
  }

  // Upload a JV Property to Firestore
  Future<void> uploadJVProperty(JVProperty jvProperty) async {
    await _firestore
        .collection('jv')
        .doc(jvProperty.id)
        .set(jvProperty.toFirestore());
  }

  // Fetch all plots
  Stream<List<Plot>> getPlots() {
    return _firestore
        .collection('plots')
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map((doc) => Plot.fromFirestore(doc)).toList(),
        );
  }

  // Fetch all JV properties
  Stream<List<JVProperty>> getJVProperties() {
    return _firestore
        .collection('jv')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => JVProperty.fromFirestore(doc))
              .toList(),
        );
  }

  // Fetch a single plot by ID
  Future<Plot?> getPlotById(String id) async {
    final doc = await _firestore.collection('plots').doc(id).get();
    return doc.exists ? Plot.fromFirestore(doc) : null;
  }

  // Fetch a single JV property by ID
  Future<JVProperty?> getJVPropertyById(String id) async {
    final doc = await _firestore.collection('jv').doc(id).get();
    return doc.exists ? JVProperty.fromFirestore(doc) : null;
  }
  
  // Fetch approved plots
  Stream<List<Plot>> getApprovedPlots() {
    return _firestore
        .collection('plots')
        .where('isApproved', isEqualTo: true)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map((doc) => Plot.fromFirestore(doc)).toList(),
        );
  }

  // Fetch approved JV properties
  Stream<List<JVProperty>> getApprovedJVProperties() {
    return _firestore
        .collection('jv')
        .where('isApproved', isEqualTo: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => JVProperty.fromFirestore(doc))
              .toList(),
        );
  }
}
