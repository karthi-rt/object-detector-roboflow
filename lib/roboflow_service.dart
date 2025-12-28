import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

class RoboflowService {
  static const String apiKey = "7B0mj1UgKaLVCHJN1Q9f";
  static const String workspace = "flutter-x6krb";
  static const String workflow = "find-snacks-chips-and-drinks";

  static Future<Map<String, int>> analyseImage(File imageFile) async {
    final bytes = await imageFile.readAsBytes();
    final base64Image = base64Encode(bytes);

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
