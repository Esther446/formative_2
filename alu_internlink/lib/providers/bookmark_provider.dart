import 'dart:async';
import 'package:flutter/material.dart';
import '../services/firestore_service.dart';

class BookmarkProvider extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();

  List<String> _bookmarkedIds = [];
  StreamSubscription<List<String>>? _subscription;

  List<String> get bookmarkedIds => _bookmarkedIds;

  bool isBookmarked(String opportunityId) =>
      _bookmarkedIds.contains(opportunityId);

  void init(String userId) {
    _subscription?.cancel();
    _subscription = _firestoreService.bookmarksStream(userId).listen((ids) {
      _bookmarkedIds = ids;
      notifyListeners();
    });
  }

  Future<void> toggle(String userId, String opportunityId) async {
    if (isBookmarked(opportunityId)) {
      await _firestoreService.removeBookmark(userId, opportunityId);
    } else {
      await _firestoreService.addBookmark(userId, opportunityId);
    }
    // Optimistic update — Firestore stream will confirm
    if (_bookmarkedIds.contains(opportunityId)) {
      _bookmarkedIds.remove(opportunityId);
    } else {
      _bookmarkedIds.add(opportunityId);
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
