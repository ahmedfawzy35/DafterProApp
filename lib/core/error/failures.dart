abstract class Failure {
  final String message;
  final String? code;

  const Failure(this.message, {this.code});
}

class ServerFailure extends Failure {
  const ServerFailure(super.message, {super.code});
}

class CacheFailure extends Failure {
  const CacheFailure(super.message, {super.code});
}

enum AuthFailureReason {
  sessionExpired,
  unauthorized, // 403
  unknown,
}

class AuthFailure extends Failure {
  final AuthFailureReason reason;

  const AuthFailure(super.message, {super.code, this.reason = AuthFailureReason.unknown});
}

class NetworkFailure extends Failure {
  const NetworkFailure() : super("No internet connection");
}
