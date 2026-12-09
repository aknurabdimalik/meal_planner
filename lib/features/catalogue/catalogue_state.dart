import '../../core/api/api_exception.dart';
import 'meal.dart';

sealed class CatalogueState {
  const CatalogueState();
}

class CatalogueLoading extends CatalogueState {
  const CatalogueLoading();
}

class CatalogueLoaded extends CatalogueState {
  const CatalogueLoaded(this.meals);
  final List<Meal> meals;
}

class CatalogueFailed extends CatalogueState {
  const CatalogueFailed(this.error);
  final ApiException error;
}
