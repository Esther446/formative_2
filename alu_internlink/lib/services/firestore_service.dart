import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/opportunity_model.dart';
import '../models/application_model.dart';
import '../models/startup_model.dart';
import '../core/constants/app_constants.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ─── STARTUPS ─────────────────────────────────────────────────────────────

  Future<void> createStartup(StartupModel startup) async {
    await _db
        .collection(AppConstants.startupsCollection)
        .doc(startup.id)
        .set(startup.toMap());
  }

  Future<StartupModel?> getStartup(String startupId) async {
    final doc = await _db
        .collection(AppConstants.startupsCollection)
        .doc(startupId)
        .get();
    return doc.exists ? StartupModel.fromFirestore(doc) : null;
  }

  Stream<StartupModel?> startupStream(String startupId) {
    return _db
        .collection(AppConstants.startupsCollection)
        .doc(startupId)
        .snapshots()
        .map((doc) => doc.exists ? StartupModel.fromFirestore(doc) : null);
  }

  Future<void> updateStartup(String startupId, Map<String, dynamic> data) async {
    await _db
        .collection(AppConstants.startupsCollection)
        .doc(startupId)
        .update(data);
  }

  Future<void> submitVerification(String startupId, String aluRecognitionId) async {
    await _db
        .collection(AppConstants.startupsCollection)
        .doc(startupId)
        .update({
      'verificationStatus': AppConstants.verificationPending,
      'aluRecognitionId': aluRecognitionId,
    });
  }

  // ─── OPPORTUNITIES ────────────────────────────────────────────────────────

  Stream<List<OpportunityModel>> opportunitiesStream({
    String? category,
    String? searchQuery,
  }) {
    Query query = _db
        .collection(AppConstants.opportunitiesCollection)
        .where('isActive', isEqualTo: true)
        .orderBy('createdAt', descending: true);

    if (category != null && category != 'All') {
      query = query.where('category', isEqualTo: category);
    }

    return query.snapshots().map((snapshot) {
      final all = snapshot.docs
          .map((doc) => OpportunityModel.fromFirestore(doc))
          .toList();
      if (searchQuery != null && searchQuery.isNotEmpty) {
        final q = searchQuery.toLowerCase();
        return all.where((o) =>
            o.title.toLowerCase().contains(q) ||
            o.startupName.toLowerCase().contains(q) ||
            o.description.toLowerCase().contains(q)).toList();
      }
      return all;
    });
  }

  Stream<List<OpportunityModel>> startupOpportunitiesStream(String startupId) {
    return _db
        .collection(AppConstants.opportunitiesCollection)
        .where('startupId', isEqualTo: startupId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) =>
            snap.docs.map((d) => OpportunityModel.fromFirestore(d)).toList());
  }

  Future<String> createOpportunity(OpportunityModel opportunity) async {
    final ref = await _db
        .collection(AppConstants.opportunitiesCollection)
        .add(opportunity.toMap());
    return ref.id;
  }

  Future<void> updateOpportunity(String id, Map<String, dynamic> data) async {
    await _db
        .collection(AppConstants.opportunitiesCollection)
        .doc(id)
        .update(data);
  }

  Future<void> deactivateOpportunity(String id) async {
    await _db
        .collection(AppConstants.opportunitiesCollection)
        .doc(id)
        .update({'isActive': false});
  }

  // ─── APPLICATIONS ──────────────────────────────────────────────────────────

  Future<String> submitApplication(ApplicationModel application) async {
    final ref = await _db
        .collection(AppConstants.applicationsCollection)
        .add(application.toMap());
    return ref.id;
  }

  Stream<List<ApplicationModel>> studentApplicationsStream(String studentId) {
    return _db
        .collection(AppConstants.applicationsCollection)
        .where('studentId', isEqualTo: studentId)
        .orderBy('appliedAt', descending: true)
        .snapshots()
        .map((snap) =>
            snap.docs.map((d) => ApplicationModel.fromFirestore(d)).toList());
  }

  Stream<List<ApplicationModel>> startupApplicationsStream(String startupId) {
    return _db
        .collection(AppConstants.applicationsCollection)
        .where('startupId', isEqualTo: startupId)
        .orderBy('appliedAt', descending: true)
        .snapshots()
        .map((snap) =>
            snap.docs.map((d) => ApplicationModel.fromFirestore(d)).toList());
  }

  Future<void> updateApplicationStatus(String appId, String status) async {
    await _db
        .collection(AppConstants.applicationsCollection)
        .doc(appId)
        .update({
      'status': status,
      'updatedAt': Timestamp.fromDate(DateTime.now()),
    });
  }

  Future<bool> hasApplied(String studentId, String opportunityId) async {
    final snap = await _db
        .collection(AppConstants.applicationsCollection)
        .where('studentId', isEqualTo: studentId)
        .where('opportunityId', isEqualTo: opportunityId)
        .limit(1)
        .get();
    return snap.docs.isNotEmpty;
  }

  // ─── BOOKMARKS ─────────────────────────────────────────────────────────────

  Future<void> addBookmark(String userId, String opportunityId) async {
    await _db
        .collection(AppConstants.bookmarksCollection)
        .doc(userId)
        .collection('saved')
        .doc(opportunityId)
        .set({'savedAt': Timestamp.fromDate(DateTime.now()), 'opportunityId': opportunityId});
  }

  Future<void> removeBookmark(String userId, String opportunityId) async {
    await _db
        .collection(AppConstants.bookmarksCollection)
        .doc(userId)
        .collection('saved')
        .doc(opportunityId)
        .delete();
  }

  Stream<List<String>> bookmarksStream(String userId) {
    return _db
        .collection(AppConstants.bookmarksCollection)
        .doc(userId)
        .collection('saved')
        .snapshots()
        .map((snap) => snap.docs.map((d) => d.id).toList());
  }
}
