import 'dart:async';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/startup_model.dart';
import '../models/opportunity_model.dart';
import '../services/firestore_service.dart';
import '../core/constants/app_constants.dart';

class StartupProvider extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();
  final _uuid = const Uuid();

  StartupModel? _startup;
  List<OpportunityModel> _startupOpportunities = [];
  bool _isLoading = false;
  bool _isSaving = false;
  String? _error;
  StreamSubscription<StartupModel?>? _startupSub;
  StreamSubscription<List<OpportunityModel>>? _oppSub;

  StartupModel? get startup => _startup;
  List<OpportunityModel> get opportunities => _startupOpportunities;
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  String? get error => _error;
  bool get isVerified => _startup?.verified == true;
  bool get isPendingVerification =>
      _startup?.verificationStatus == AppConstants.verificationPending;

  void init(String startupId) {
    _isLoading = true;
    notifyListeners();

    _startupSub?.cancel();
    _startupSub = _firestoreService.startupStream(startupId).listen((startup) {
      _startup = startup;
      _isLoading = false;
      notifyListeners();
    });

    _oppSub?.cancel();
    _oppSub = _firestoreService.startupOpportunitiesStream(startupId).listen(
      (list) {
        _startupOpportunities = list;
        notifyListeners();
      },
    );
  }

  Future<String?> createStartup({
    required String ownerId,
    required String name,
    required String tagline,
    required String description,
    required String category,
    int? teamSize,
    String? website,
  }) async {
    _isSaving = true;
    notifyListeners();
    try {
      final id = _uuid.v4();
      final startup = StartupModel(
        id: id,
        name: name,
        tagline: tagline,
        description: description,
        category: category,
        ownerId: ownerId,
        teamSize: teamSize,
        website: website,
        createdAt: DateTime.now(),
      );
      await _firestoreService.createStartup(startup);
      _isSaving = false;
      notifyListeners();
      return id;
    } catch (e) {
      _error = e.toString();
      _isSaving = false;
      notifyListeners();
      return null;
    }
  }

  Future<bool> postOpportunity({
    required String title,
    required String description,
    required String category,
    required List<String> skills,
    required String type,
    required String location,
    String? weeklyHours,
    String? duration,
  }) async {
    if (_startup == null) return false;
    _isSaving = true;
    notifyListeners();
    try {
      final opp = OpportunityModel(
        id: '',
        startupId: _startup!.id,
        startupName: _startup!.name,
        startupLogoUrl: _startup!.logoUrl,
        title: title,
        description: description,
        category: category,
        skills: skills,
        type: type,
        location: location,
        weeklyHours: weeklyHours,
        duration: duration,
        createdAt: DateTime.now(),
      );
      await _firestoreService.createOpportunity(opp);
      _isSaving = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isSaving = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> submitVerification(String aluRecognitionId) async {
    if (_startup == null) return;
    await _firestoreService.submitVerification(_startup!.id, aluRecognitionId);
  }

  @override
  void dispose() {
    _startupSub?.cancel();
    _oppSub?.cancel();
    super.dispose();
  }
}
