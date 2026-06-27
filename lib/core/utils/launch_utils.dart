import 'package:url_launcher/url_launcher.dart';

Future<bool> launchPhoneCall(String phone) async {
  final cleaned = phone.replaceAll(RegExp(r'[^\d+]'), '');
  final uri = Uri.parse('tel:$cleaned');
  return launchUrl(uri, mode: LaunchMode.externalApplication);
}

Future<bool> launchWhatsApp(String phone, {String? message}) async {
  final cleaned = phone.replaceAll(RegExp(r'[^\d]'), '');
  final text = message != null ? Uri.encodeComponent(message) : '';
  final uri = Uri.parse(
    'https://wa.me/$cleaned${text.isNotEmpty ? '?text=$text' : ''}',
  );
  return launchUrl(uri, mode: LaunchMode.externalApplication);
}

/// Partage un texte via WhatsApp (sans numéro destinataire — choix du contact).
Future<bool> shareTextViaWhatsApp(String message) async {
  final uri = Uri.parse('https://wa.me/?text=${Uri.encodeComponent(message)}');
  return launchUrl(uri, mode: LaunchMode.externalApplication);
}

Future<bool> launchEmail(String email, {String? subject, String? body}) async {
  final uri = Uri(
    scheme: 'mailto',
    path: email,
    query: _encodeQuery({
      if (subject != null) 'subject': subject,
      if (body != null) 'body': body,
    }),
  );
  return launchUrl(uri, mode: LaunchMode.externalApplication);
}

Future<bool> launchDirections({
  required double latitude,
  required double longitude,
  String? label,
}) async {
  final name = label != null ? Uri.encodeComponent(label) : 'Destination';
  final uri = Uri.parse('geo:$latitude,$longitude?q=$latitude,$longitude($name)');
  return launchUrl(uri, mode: LaunchMode.externalApplication);
}

String? _encodeQuery(Map<String, String> params) {
  if (params.isEmpty) return null;
  return params.entries
      .map((e) =>
          '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value)}')
      .join('&');
}
