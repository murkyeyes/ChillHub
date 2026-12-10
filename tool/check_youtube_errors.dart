import 'dart:io';
import 'package:chillhub/domain/youtube_failure.dart';

void main() {
  for (final code in [101, 150]) {
    final text = youtubeFailureMessage(code);
    if (!text.contains('không cho phát nhúng') ||
        text.contains('Kiểm tra mạng')) {
      throw StateError('Embedding restriction misclassified: $code');
    }
  }
  final cases = <Object, String>{
    100: 'riêng tư',
    153: 'referrer',
    2: 'ID video',
    5: 'định dạng',
    'network': 'Kiểm tra mạng',
    999: 'mã 999',
  };
  for (final entry in cases.entries) {
    if (!youtubeFailureMessage(entry.key).contains(entry.value)) {
      throw StateError('Wrong recovery guidance: ${entry.key}');
    }
  }
  stdout.writeln('YouTube error classification: 8 cases passed.');
}
