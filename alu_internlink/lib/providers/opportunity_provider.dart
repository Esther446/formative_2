import 'dart:async';
import 'package:flutter/material.dart';
import '../models/opportunity_model.dart';
import '../services/firestore_service.dart';

class OpportunityProvider extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();

  List<OpportunityModel> _opportunities = [];
  List<OpportunityModel> _filteredOpportunities = [];
  bool _isLoading = true;
  String? _error;
  String _selectedCategory = 'All';
  String _searchQuery = '';
  StreamSubscription<List<OpportunityModel>>? _subscription;

  List<OpportunityModel> get opportunities => _filteredOpportunities;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get selectedCategory => _selectedCategory;
  String get searchQuery => _searchQuery;

  List<OpportunityModel> get recommended => _opportunities.take(3).toList();

  void init() {
    _listenToOpportunities();
  }

  void _listenToOpportunities() {
    _isLoading = true;
    notifyListeners();

    _subscription?.cancel();
    _subscription = _firestoreService
        .opportunitiesStream(
          category: _selectedCategory == 'All' ? null : _selectedCategory,
          searchQuery: _searchQuery.isEmpty ? null : _searchQuery,
        )
        .listen(
      (list) {
        _opportunities = list;
        _applyFilters();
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

  void _applyFilters() {
    _filteredOpportunities = _opportunities;
  }

  void setCategory(String category) {
    if (_selectedCategory == category) return;
    _selectedCategory = category;
    _listenToOpportunities();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    _listenToOpportunities();
  }

  void clearFilters() {
    _selectedCategory = 'All';
    _searchQuery = '';
    _listenToOpportunities();
  }

  List<OpportunityModel> getRecommendedForSkills(List<String> skills) {
    if (skills.isEmpty) return _opportunities.take(5).toList();
    final lower = skills.map((s) => s.toLowerCase()).toList();
    final scored = _opportunities.map((opp) {
      final match = opp.skills.where((s) => lower.contains(s.toLowerCase())).length;
      return MapEntry(opp, match);
    }).toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return scored.where((e) => e.value > 0).map((e) => e.key).take(5).toList();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
