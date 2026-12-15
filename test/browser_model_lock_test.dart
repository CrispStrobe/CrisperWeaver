// The web app refuses any model that is not in web/speech/model-lock.json, and
// one missing entry breaks its whole CrispASR model list. The live smoke test
// only sees that after a deployment.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('every ASR model of the baked catalogue is in the browser lock', () {
    final lock =
        (jsonDecode(File('web/speech/model-lock.json').readAsStringSync())
            as Map)['repositories'] as Map;
    final catalogue =
        jsonDecode(File('assets/models/catalog.json').readAsStringSync())
            as List;
    final url =
        RegExp(r'^https://huggingface\.co/([^/]+/[^/]+)/resolve/([^/]+)/(.+)$');
    final missing = [
      for (final m in catalogue.cast<Map<String, dynamic>>())
        if (m['kind'] == 'asr')
          if (url.firstMatch(m['url'] as String) case final u?)
            if (lock[u[1]] case final repo
                when repo == null ||
                    !(repo['files'] as Map).containsKey(u[3]) ||
                    !['main', repo['revision']].contains(u[2]))
              m['name'],
    ];
    expect(missing, isEmpty,
        reason: 'Add them with python3 scripts/lock_browser_models.py');
  });
}
