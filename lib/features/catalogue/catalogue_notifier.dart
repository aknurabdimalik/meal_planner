import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'catalogue_state.dart';
import 'meal_repository.dart';

class CatalogueNotifier extends ChangeNotifier {
  CatalogueNotifier(this._repository);

  final MealRepository _repository;

  static const _debounceTime = Duration(milliseconds: 400);

  CatalogueState _state = const CatalogueLoading();
  CatalogueState get state => _state;

  String _query = '';
  String get query => _query;

  int _requestId = 0;
  bool _disposed = false;
  Timer? _debounce;

  /// Поиск по мере ввода: ждём паузу 400 мс, потом один запрос.
  void searchAsYouType(String text) {
    _debounce?.cancel();
    _debounce = Timer(_debounceTime, () => unawaited(search(text)));
  }

  Future<void> search(String query) async {
    _debounce?.cancel();
    _query = query.trim();
    final id = ++_requestId;
    _state = const CatalogueLoading();
    notifyListeners();

    try {
      final result = await _repository.search(_query);
      if (id != _requestId || _disposed) return;
      _state = CatalogueLoaded(result.meals, cachedAt: result.cachedAt);
    } on ApiException catch (error) {
      if (id != _requestId || _disposed) return;
      _state = CatalogueFailed(error);
    }
    notifyListeners();
  }

  Future<void> retry() => search(_query);

  @override
  void dispose() {
    _disposed = true;
    _debounce?.cancel();
    super.dispose();
  }
}
