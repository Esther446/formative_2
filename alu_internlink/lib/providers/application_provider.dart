import 'dart:async';
import 'package:flutter/material.dart';
import '../models/application_model.dart';
import '../services/firestore_service.dart';

class ApplicationProvider extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();

  List<ApplicationModel> _applications = [];
  bool _isLoading = false;
  String? _error;
  bool _isSubmitting = false;
  StreamSubscription<List<ApplicationModel>>? _subscription;

  List<ApplicationModel> get applications => _applications;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isSubmitting => _isSubmitting;

  // Filtered by status
  List<ApplicationModel> get applied =>
      _applications.where((a) => a.status == 'applied').toList();
  List<ApplicationModel> get underReview =>
      _applications.where((a) => a.status == 'under_review').toList();
  List<ApplicationModel> get shortlisted =>
      _applications.where((a) => a.status == 'shortlisted').toList();
  List<ApplicationModel> get accepted =>
      _applications.where((a) => a.status == 'accepted').toList();

  void listenToStudentApplications(String studentId) {
    _isLoading = true;
    notifyListeners();
    _subscription?.cancel();
    _subscription = _firestoreService.studentApplicationsStream(studentId).listen(
      (list) {
        _applications = list;
        _isLoading = false;
        notifyListeners();
      },
      onError: (e) {
        _error = e.toString();
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  void listenToStartupApplications(String startupId) {
    _isLoading = true;
    notifyListeners();
    _subscription?.cancel();
    _subscription = _firestoreService.startupApplicationsStream(startupId).listen(
      (list) {
        _applications = list;
        _isLoading = false;
        notifyListeners();
      },
      onError: (e) {
        _error = e.toString();
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  Future<bool> submitApplication(ApplicationModel application) async {
    _isSubmitting = true;
    _error = null;
    notifyListeners();
    try {
      final hasApplied = await _firestoreService.hasApplied(
        application.studentId,
        application.opportunityId,
      );
      if (hasApplied) {
        _error = 'You have already applied for this opportunity.';
        _isSubmitting = false;
        notifyListeners();
        return false;
      }
      await _firestoreService.submitApplication(application);
      _isSubmitting = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isSubmitting = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> updateStatus(String appId, String status) async {
    await _firestoreService.updateApplicationStatus(appId, status);
  }

  Future<bool> checkHasApplied(String studentId, String opportunityId) async {
    return _firestoreService.hasApplied(studentId, opportunityId);
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
