import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:offline_test/services/api_service.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'api_provider.g.dart';

@Riverpod(keepAlive: true)
ApiService api(Ref ref) {
  return ApiService(baseUrl: 'http://localhost:3000/api');
}
