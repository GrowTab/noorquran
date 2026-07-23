import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:noor_quran/core/error/exceptions.dart';
import 'package:noor_quran/core/error/failures.dart';
import 'package:noor_quran/core/network/network_info.dart';
import 'package:noor_quran/features/qibla/data/datasources/qibla_remote_datasource.dart';
import 'package:noor_quran/features/qibla/data/repositories/qibla_repository_impl.dart';
import 'package:noor_quran/features/qibla/domain/entities/qibla_direction.dart';

class MockRemoteDataSource extends Mock implements QiblaRemoteDataSource {}

class MockNetworkInfo extends Mock implements NetworkInfo {}

void main() {
  late QiblaRepositoryImpl repository;
  late MockRemoteDataSource remoteDataSource;
  late MockNetworkInfo networkInfo;

  const tDirection = QiblaDirection(bearingDegrees: 292.5, distanceKm: 4000);

  setUp(() {
    remoteDataSource = MockRemoteDataSource();
    networkInfo = MockNetworkInfo();
    repository = QiblaRepositoryImpl(remoteDataSource: remoteDataSource, networkInfo: networkInfo);
  });

  test('returns Right(QiblaDirection) when the remote call succeeds', () async {
    when(() => remoteDataSource.getQiblaDirection(latitude: any(named: 'latitude'), longitude: any(named: 'longitude')))
        .thenAnswer((_) async => tDirection);

    final result = await repository.getQiblaDirection(latitude: 40.7, longitude: -74.0);

    expect(result, const Right<Object, QiblaDirection>(tDirection));
  });

  test('returns NetworkFailure when offline and the remote call throws ServerException', () async {
    when(() => remoteDataSource.getQiblaDirection(latitude: any(named: 'latitude'), longitude: any(named: 'longitude')))
        .thenThrow(const ServerException());
    when(() => networkInfo.isConnected).thenAnswer((_) async => false);

    final result = await repository.getQiblaDirection(latitude: 40.7, longitude: -74.0);

    expect(result.isLeft(), isTrue);
    result.fold((failure) => expect(failure, isA<NetworkFailure>()), (_) => fail('expected Left'));
  });

  test('returns ServerFailure when online and the remote call throws ServerException', () async {
    when(() => remoteDataSource.getQiblaDirection(latitude: any(named: 'latitude'), longitude: any(named: 'longitude')))
        .thenThrow(const ServerException('boom'));
    when(() => networkInfo.isConnected).thenAnswer((_) async => true);

    final result = await repository.getQiblaDirection(latitude: 40.7, longitude: -74.0);

    expect(result.isLeft(), isTrue);
    result.fold((failure) => expect(failure, isA<ServerFailure>()), (_) => fail('expected Left'));
  });
}
