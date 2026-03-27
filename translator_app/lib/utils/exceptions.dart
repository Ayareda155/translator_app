abstract class TranslatorException implements Exception {
  final String message;
  final String? details;

  const TranslatorException(this.message, {this.details});

  @override
  String toString() =>
      'TranslatorException: $message${details != null ? ' ($details)' : ''}';
}

class NoInternetException extends TranslatorException {
  const NoInternetException()
      : super(
          'لا يوجد اتصال بالإنترنت',
          details: 'تحقق من اتصال الواي فاي أو البيانات',
        );
}

class ApiException extends TranslatorException {
  final int? statusCode;

  const ApiException(String message, {this.statusCode, String? details})
      : super(message, details: details);

  factory ApiException.fromStatusCode(int code) {
    switch (code) {
      case 400:
        return const ApiException('طلب غير صحيح', statusCode: 400);
      case 429:
        return const ApiException('تجاوزت الحد المسموح به',
            statusCode: 429, details: 'حاول مرة أخرى بعد قليل');
      case 500:
        return const ApiException('خطأ في الخادم',
            statusCode: 500, details: 'المشكلة من جانب الخادم، حاول لاحقاً');
      default:
        return ApiException('خطأ في الاتصال', statusCode: code);
    }
  }
}

class CacheException extends TranslatorException {
  const CacheException(super.message, {super.details});
}

class SameLanguageException extends TranslatorException {
  const SameLanguageException() : super('لغة المصدر والهدف متشابهة');
}

class InvalidInputException extends TranslatorException {
  const InvalidInputException(super.message);
}

class TimeoutException extends TranslatorException {
  const TimeoutException()
      : super('انتهت مهلة الطلب', details: 'الاتصال بطيء، حاول مرة أخرى');
}
