import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:image/image.dart' as img;

class RoboflowService {
  static const String apiKey = "7B0mj1UgKaLVCHJN1Q9f";
  static const String workspace = "flutter-x6krb";
  static const String workflow = "find-snacks-chips-and-drinks";

  static Future<Map<String, int>> analyseImage(File imageFile) async {
    // Read file bytes
    final bytes = await imageFile.readAsBytes();

    // Decode image
    final original = img.decodeImage(bytes);

    // Resize to smaller size (e.g., 640px wide)
    final resized = img.copyResize(original!, width: 640);

    // Encode back to JPEG
    final resizedBytes = img.encodeJpg(resized);

    // Convert to base64
    final base64Image = base64Encode(resizedBytes);

    final response = await http.post(
      Uri.parse("https://serverless.roboflow.com/$workspace/workflows/$workflow"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "api_key": apiKey,
        "inputs": {
          "image": {"type": "base64", "value": base64Image}
        }
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      print("JSON ENCODED DATA --> ${jsonEncode(data)}");

      final outputs = data["outputs"] as List;
      final predictionsObj = outputs.first["predictions"];
      final predictions = predictionsObj["predictions"] as List;
      return _countObjects(predictions);
    } else {
      throw Exception("Roboflow error: ${response.body}");
    }
  }

  static Map<String, int> _countObjects(List predictions) {
    final counts = <String, int>{};
    for (var pred in predictions) {
      final label = pred["class"];
      counts[label] = (counts[label] ?? 0) + 1;
    }
    return counts;
  }
}