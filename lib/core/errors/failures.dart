/// Typed failures surfaced to the UI. Every failure carries a user-facing message.
sealed class Failure implements Exception {
  const Failure(this.message);
  final String message;

  @override
  String toString() => message;
}

class NoInternetFailure extends Failure {
  const NoInternetFailure()
      : super('No internet connection. Check your network and try again.');
}

class TimeoutFailure extends Failure {
  const TimeoutFailure()
      : super('The request took too long. Please try again.');
}

class InvalidResponseFailure extends Failure {
  const InvalidResponseFailure()
      : super('The server sent a response we could not understand.');
}

class ServerFailure extends Failure {
  ServerFailure([int? statusCode])
      : super(
          statusCode == null
              ? 'Something went wrong on the server.'
              : 'Server error ($statusCode). Please try again later.',
        );
}

class UnknownFailure extends Failure {
  const UnknownFailure() : super('Something went wrong. Please try again.');
}

class AuthFailure extends Failure {
  const AuthFailure(super.message);
}
