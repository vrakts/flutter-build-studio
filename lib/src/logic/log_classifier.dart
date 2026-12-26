/// Colours console lines by what they look like.
library;

enum LogLevel { normal, dim, command, success, warning, error }

final _error = RegExp(
  r'\berror\b|\bfailed\b|failure|exception|✗|\[x\]|could not|cannot find|not found|fatal',
  caseSensitive: false,
);
final _noError = RegExp(r'\b0 errors?\b|no errors|no issues found', caseSensitive: false);
final _warning = RegExp(r'\bwarning\b|\[!\]|deprecated|^\s*!\s|\bwarn\b', caseSensitive: false);
final _success = RegExp(
  r'✓|√|^\s*built\s|\bbuild successful\b|\bsucceeded\b|no issues found|all tests passed|got dependencies',
  caseSensitive: false,
);
final _dim = RegExp(r'^\s*(\[\s*\+?\d+\s*ms\]|Running |Resolving dependencies|Downloading )');

LogLevel classifyLine(String line) {
  if (line.trim().isEmpty) return LogLevel.normal;
  if (_error.hasMatch(line) && !_noError.hasMatch(line)) return LogLevel.error;
  if (_warning.hasMatch(line)) return LogLevel.warning;
  if (_success.hasMatch(line)) return LogLevel.success;
  if (_dim.hasMatch(line)) return LogLevel.dim;
  return LogLevel.normal;
}
