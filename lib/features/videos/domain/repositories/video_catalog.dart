import 'package:dartz/dartz.dart';
import 'package:haditv/core/error/failure.dart';
import 'package:haditv/features/videos/domain/entities/video.dart';
import 'video_repository.dart';

extension VideoCatalog on VideoRepository {
  Future<Either<Failure, List<Video>>> findInCatalog(
    bool Function(Video) matches, {
    bool stopAtFirstMatch = false,
    bool Function()? shouldContinue,
  }) async {
    const pageSize = 200;
    final results = <Video>[];
    final seen = <int>{};
    var offset = 0;
    while (shouldContinue?.call() ?? true) {
      final result = await getVideos(start: offset, limit: pageSize);
      final failure = result.fold<Failure?>((error) => error, (_) => null);
      if (failure != null) return Left(failure);
      final page = result.getOrElse(() => const []);
      if (page.isEmpty) break;

      var hasNewVideos = false;
      for (final video in page) {
        if (!seen.add(video.id)) continue;
        hasNewVideos = true;
        if (matches(video)) {
          results.add(video);
          if (stopAtFirstMatch) return Right(results);
        }
      }
      if (!hasNewVideos) break;
      offset += page.length;
    }
    return Right(results);
  }
}
