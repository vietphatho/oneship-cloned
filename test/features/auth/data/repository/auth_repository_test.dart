import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oneship_mobile/core/base/models/base_response.dart';
import 'package:oneship_mobile/features/auth/data/data_sources/auth_api.dart';
import 'package:oneship_mobile/features/auth/data/models/request/login_request.dart';
import 'package:oneship_mobile/features/auth/data/repository/auth_repository.dart';
import 'package:oneship_mobile/features/auth/data/repository/auth_repository_impl.dart';

class MockAuthApi extends Mock implements AuthApi {}

class FakeLoginRequest extends Fake implements LoginRequest {}

void main() {
  late AuthRepository repository;
  late MockAuthApi api;

  setUp(() {
    api = MockAuthApi();
    repository = AuthRepositoryImpl(api);
  });

  setUpAll(() {
    registerFallbackValue(FakeLoginRequest());
  });

  test('login success → no exception', () async {
    when(
      () => api.login(any()),
    ).thenAnswer((_) async => BaseResponse(success: true));

    LoginRequest request = LoginRequest(
      username: '0987654321',
      password: '123456',
    );
    await repository.login(request);

    verify(() => api.login(request)).called(1);
  });
}
