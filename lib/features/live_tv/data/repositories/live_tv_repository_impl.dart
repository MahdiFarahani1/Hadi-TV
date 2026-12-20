import 'package:dartz/dartz.dart';
import 'package:haditv/core/error/failure.dart';
import 'package:haditv/features/live_tv/domain/entities/live_channel.dart';
import 'package:haditv/features/live_tv/domain/repositories/live_tv_repository.dart';
import 'package:haditv/features/live_tv/data/datasources/live_tv_remote_data_source.dart';

class LiveTvRepositoryImpl implements LiveTvRepository {
  final LiveTvRemoteDataSource remoteDataSource;

  LiveTvRepositoryImpl(this.remoteDataSource);

  List<LiveChannel>? _cached;
  final Stopwatch _cacheAge = Stopwatch();
  Future<Either<Failure, List<LiveChannel>>>? _pending;

  @override
  Future<Either<Failure, List<LiveChannel>>> getLiveChannels() {
    final cached = _cached;
    if (cached != null && _cacheAge.elapsed < const Duration(seconds: 30)) {
      return Future.value(Right(cached));
    }
    return _pending ??= _fetch().whenComplete(() => _pending = null);
  }

  Future<Either<Failure, List<LiveChannel>>> _fetch() async {
    try {
      final models = await remoteDataSource.getLiveChannels();
      final channels = List<LiveChannel>.unmodifiable(
        models
            .map((model) => model.toEntity())
            .where((channel) => channel.isLive),
      );
      if (channels.isNotEmpty) {
        _cached = channels;
        _cacheAge
          ..reset()
          ..start();
      }
      return Right(channels);
    } on Failure catch (f) {
      return Left(f);
    } catch (e) {
      return Left(UnexpectedFailure(e.toString()));
    }
  }
}
