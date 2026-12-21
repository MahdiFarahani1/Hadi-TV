import 'package:dartz/dartz.dart';
import 'package:haditv/core/error/failure.dart';
import 'package:haditv/features/home/domain/entities/home_content.dart';
import 'package:haditv/features/home/domain/repositories/home_repository.dart';
import 'package:haditv/features/videos/domain/repositories/video_repository.dart';
import 'package:haditv/features/articles/domain/repositories/article_repository.dart';
import 'package:haditv/features/videos/domain/entities/video.dart';
import 'package:haditv/features/articles/domain/entities/article.dart';

class HomeRepositoryImpl implements HomeRepository {
  final VideoRepository videoRepository;
  final ArticleRepository articleRepository;

  HomeRepositoryImpl({
    required this.videoRepository,
    required this.articleRepository,
  });

  @override
  Future<Either<Failure, HomeContent>> getHomeContent() async {
    try {
      final (videos, articles) = await (
        videoRepository.getVideos(start: 0, limit: 10),
        articleRepository.getArticles(),
      ).wait;
      final failure = videos.fold<Failure?>((error) => error, (_) => null);
      if (failure != null && articles.isLeft()) return Left(failure);

      return Right(
        HomeContent(
          latestArticles: articles.getOrElse(() => <Article>[]),
          latestVideos: videos.getOrElse(() => <Video>[]),
        ),
      );
    } on Failure catch (f) {
      return Left(f);
    } catch (e) {
      return Left(UnexpectedFailure(e.toString()));
    }
  }
}
