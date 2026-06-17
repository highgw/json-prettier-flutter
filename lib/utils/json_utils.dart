import 'dart:convert';

typedef JsonResult = ({String output, String? error});

class JsonUtils {
  // TODO indent custom 기능
  static const _encoder = JsonEncoder.withIndent('  ');

  /// ---------------------------------------------------------------------------------------------------
  /// [Func] format (prettier)
  ///
  /// * input: String, output JsonResult
  /// * prettier 수행
  /// ---------------------------------------------------------------------------------------------------
  static JsonResult format(String input) {
    if (input.trim().isEmpty) return (output: '', error: null);
    try {
      final object = jsonDecode(input);
      return (output: _encoder.convert(object), error: null);
    } on FormatException catch (e) {
      return (output: '', error: e.message);
    }
  }

  /// ---------------------------------------------------------------------------------------------------
  /// [Func] minify
  ///
  /// * input: String, output JsonResult
  /// * minify 수행
  /// ---------------------------------------------------------------------------------------------------
  static JsonResult minify(String input) {
    if (input.trim().isEmpty) return (output: '', error: null);
    try {
      final object = jsonDecode(input);
      return (output: jsonEncode(object), error: null);
    } on FormatException catch (e) {
      return (output: '', error: e.message);
    }
  }

  /// ---------------------------------------------------------------------------------------------------
  /// [Func] validate
  ///
  /// * input: String, output String?
  /// * 입력이 유효한 JSON인지 검사
  /// * empty => null
  /// ---------------------------------------------------------------------------------------------------
  static String? validate(String input) {
    if (input.trim().isEmpty) return null;
    try {
      jsonDecode(input);
      return null;
    } on FormatException catch (e) {
      return e.message;
    }
  }
}
