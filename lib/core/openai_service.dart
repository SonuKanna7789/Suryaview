import 'package:dio/dio.dart';
import 'constants.dart';

class OpenAIService {
  static const _endpoint = 'https://api.openai.com/v1/images/generations';

  final Dio _dio;

  OpenAIService({Dio? dio})
      : _dio = dio ??
            Dio(BaseOptions(
              connectTimeout: const Duration(seconds: 30),
              receiveTimeout: const Duration(seconds: 60),
            ));

  /// Generates a photorealistic DALL-E 3 image of a Telangana rooftop with
  /// [panelCount] panels and a [systemSizeKw] kW system installed.
  /// Returns the temporary image URL (valid for ~1 hour per OpenAI policy).
  /// Throws a [String] error message on failure.
  Future<String> generateRoofVisualization({
    required int panelCount,
    required double systemSizeKw,
  }) async {
    final prompt =
        'Aerial view of an Indian residential rooftop in Telangana with '
        '$panelCount solar panels installed, realistic, sunny day, '
        'showing ${systemSizeKw}kW solar system, photorealistic';

    try {
      final response = await _dio.post(
        _endpoint,
        options: Options(headers: {
          'Authorization': 'Bearer ${AppConstants.openAiApiKey}',
          'Content-Type': 'application/json',
        }),
        data: {
          'model': 'dall-e-3',
          'prompt': prompt,
          'n': 1,
          'size': '1024x1024',
          'quality': 'standard',
          'response_format': 'url',
        },
      );

      final url = response.data['data'][0]['url'] as String;
      return url;
    } on DioException catch (e) {
      final body = e.response?.data;
      final message = (body is Map && body['error'] is Map)
          ? (body['error']['message'] as String?) ?? 'Image generation failed'
          : 'Image generation failed';
      throw message;
    }
  }
}

final openAIService = OpenAIService();
