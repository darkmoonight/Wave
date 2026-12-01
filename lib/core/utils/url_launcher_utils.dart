import 'package:url_launcher/url_launcher.dart';

/// Opens [uri] in an external browser or app.
///
/// Only `http`/`https` URLs with a non-empty host are allowed.
Future<void> launchExternalUrl(String uri) async {
  final url = Uri.tryParse(uri);
  if (url == null ||
      !(url.isScheme('http') || url.isScheme('https')) ||
      url.host.isEmpty) {
    throw Exception('Could not launch URL');
  }
  if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
    throw Exception('Could not launch URL');
  }
}
