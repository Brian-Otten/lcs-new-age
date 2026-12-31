import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';

// ignore: avoid_web_libraries_in_flutter
import 'package:web/web.dart' as web;

/// Read from the web server directly, including under a nested base href.
/// The request can run before the service worker controls the first page.
Future<String?> readGameplayIni() async {
  final url = Uri.parse(web.document.baseURI).resolve('gameplay.ini');
  final controller = web.AbortController();
  final timeout = Timer(
    const Duration(seconds: 5),
    () => controller.abort('Reading gameplay.ini timed out'.toJS),
  );
  try {
    final response = await web.window
        .fetch(
          url.toString().toJS,
          web.RequestInit(
            cache: 'no-store',
            mode: 'same-origin',
            signal: controller.signal,
          ),
        )
        .toDart;
    if (response.status == 404 ||
        response.status == 410 ||
        response.status == 204) {
      return null;
    }
    if (!response.ok) {
      throw FormatException(
        'Could not read gameplay.ini (HTTP ${response.status}).',
      );
    }
    // Some hosts serve the application shell for every missing path.
    final contentType = response.headers.get('content-type');
    if (contentType?.toLowerCase().startsWith('text/html') ?? false) {
      return null;
    }
    final bytes = await response.arrayBuffer().toDart;
    return utf8.decode(bytes.toDart.asUint8List());
  } finally {
    timeout.cancel();
  }
}
