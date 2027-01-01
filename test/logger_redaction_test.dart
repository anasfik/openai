import 'package:dart_openai/src/core/utils/logger.dart';
import 'package:test/test.dart';

void main() {
  test('redactHeaders hides sensitive values and keeps the rest', () {
    final redacted = OpenAILogger.redactHeaders({
      'Authorization': 'Bearer sk-secret',
      'x-api-key': 'abc123',
      'api-key': 'abc123',
      'Cookie': 'session=xyz',
      'OpenAI-Organization': 'org-1',
      'X-Trace': 'visible',
    });

    expect(redacted['Authorization'], '****');
    expect(redacted['x-api-key'], '****');
    expect(redacted['api-key'], '****');
    expect(redacted['Cookie'], '****');
    expect(redacted['OpenAI-Organization'], 'org-1');
    expect(redacted['X-Trace'], 'visible');
  });
}
