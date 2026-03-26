import '../error/failures.dart';

/// Unified state management for UI controllers.
/// Replaces multiple booleans (isLoading, isError) with a single source of truth.
abstract class ViewState<T> {
  const ViewState();
}

class Initial<T> extends ViewState<T> {
  const Initial();
}

class Loading<T> extends ViewState<T> {
  const Loading();
}

class Success<T> extends ViewState<T> {
  final T data;
  const Success(this.data);
}

class Error<T> extends ViewState<T> {
  final Failure failure;
  const Error(this.failure);

  String get message => failure.message;
}
