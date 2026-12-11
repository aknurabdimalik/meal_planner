import '../../core/api/api_exception.dart';
import 'shopping_item.dart';

sealed class ShoppingState {
  const ShoppingState();
}

class ShoppingLoading extends ShoppingState {
  const ShoppingLoading();
}

class ShoppingLoaded extends ShoppingState {
  const ShoppingLoaded(this.items);
  final List<ShoppingItem> items;
}

class ShoppingFailed extends ShoppingState {
  const ShoppingFailed(this.error);
  final ApiException error;
}
