import '../../core/api/api_exception.dart';
import 'meal_plan.dart';

sealed class PlanState {
  const PlanState();
}

class PlanLoading extends PlanState {
  const PlanLoading();
}

class PlanLoaded extends PlanState {
  const PlanLoaded(this.plans);
  final List<MealPlan> plans;
}

class PlanFailed extends PlanState {
  const PlanFailed(this.error);
  final ApiException error;
}
