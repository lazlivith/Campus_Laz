import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:http/http.dart' as http;

class UploadService {
  // 🔑 Clé API ImgBB
  final String _apiKey = "a8ec8020dd3504851c803d2038cdc761";

  /// Upload une image vers ImgBB et retourne l'URL
  Future<String?> uploadImage(File imageFile) async {
    try {
      print(' Début upload ImgBB...');
      
      // Préparation de la requête MultiPart
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('https://api.imgbb.com/1/upload?key=$_apiKey'),
      );

      // Ajout du fichier image
      request.files.add(
        await http.MultipartFile.fromPath('image', imageFile.path),
      );

      // Envoi de la requête
      var response = await request.send();

      if (response.statusCode == 200) {
        // Conversion de la réponse
        var responseData = await response.stream.toBytes();
        var responseString = String.fromCharCodes(responseData);
        var jsonResponse = jsonDecode(responseString);
        
        // Extraction de l'URL directe
        String imageUrl = jsonResponse['data']['url'];
        print('✅ Image uploadée: $imageUrl');
        return imageUrl;
      } else {
        print(' Erreur ImgBB: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      print(' Erreur lors de l\'upload: $e');
      return null;
    }
  }

  /// Upload une image via bytes (utile pour Web) et retourne l'URL
  Future<String?> uploadImageBytes(Uint8List imageBytes, {String filename = 'image.jpg'}) async {
    try {
      print(' Début upload ImgBB (bytes)...');

      final request = http.MultipartRequest(
        'POST',
        Uri.parse('https://api.imgbb.com/1/upload?key=$_apiKey'),
      );

      request.files.add(
        http.MultipartFile.fromBytes('image', imageBytes, filename: filename),
      );

      final response = await request.send();

      if (response.statusCode == 200) {
        final responseData = await response.stream.toBytes();
        final responseString = String.fromCharCodes(responseData);
        final jsonResponse = jsonDecode(responseString);

        final String imageUrl = jsonResponse['data']['url'];
        print('✅ Image uploadée: $imageUrl');
        return imageUrl;
      } else {
        print('❌ Erreur ImgBB: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      print('❌ Erreur lors de l\'upload (bytes): $e');
      return null;
    }
  }
}
