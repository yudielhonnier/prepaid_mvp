import 'dart:typed_data';

import 'package:http/http.dart' as http;

class ImageRemoteRepository {
  ImageRemoteRepository();

  Future<Uint8List?> getImage(String imageUrl) async {
    final http.Response response = await http.get(Uri.parse(imageUrl));
    if (response.statusCode == 200) {
      return response.bodyBytes;
    }
    return null;
  }
}
