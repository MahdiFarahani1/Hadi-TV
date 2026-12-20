import 'package:dartz/dartz.dart';
import 'package:haditv/core/error/failure.dart';
import 'package:haditv/features/search/domain/repositories/search_repository.dart';
import 'package:haditv/features/search/data/datasources/search_local_data_source.dart';
import 'package:haditv/features/videos/domain/repositories/video_repository.dart';
import 'package:haditv/features/videos/domain/repositories/video_catalog.dart';
import 'package:haditv/features/articles/domain/repositories/article_repository.dart';
import 'package:haditv/features/videos/domain/entities/video.dart';
import 'package:haditv/features/articles/domain/entities/article.dart';

class SearchRepositoryImpl implements SearchRepository {
  final VideoRepository videoRepository;
  final ArticleRepository articleRepository;
  final SearchLocalDataSource searchLocalDataSource;

  SearchRepositoryImpl({
    required this.videoRepository,
    required this.articleRepository,
    required this.searchLocalDataSource,
  });

  @override
  Future<Either<Failure, SearchResults>> performSearch(
    String query, {
    bool Function()? shouldContinue,
  }) async {
    final term = query.trim().toLowerCase();
    final (videosResult, articlesResult) = await (
      videoRepository.findInCatalog(
        (video) =>
            video.title.toLowerCase().contains(term) ||
            (video.description?.toLowerCase().contains(term) ?? false),
        shouldContinue: shouldContinue,
      ),
      articleRepository.getArticles(),
    ).wait;
    final failure = videosResult.fold<Failure?>((error) => error, (_) => null);
    if (failure != null && articlesResult.isLeft()) return Left(failure);
    final videos = videosResult.getOrElse(() => <Video>[]);
    final articlesList = articlesResult.getOrElse(() => <Article>[]);
    final articles = articlesList
        .where((a) => a.title.toLowerCase().contains(term))
        .toList();

    return Right((videos: videos, articles: articles));
  }

  @override
  List<String> getRecentSearches() => searchLocalDataSource.getRecentSearches();

  @override
  Future<void> saveRecentSearches(List<String> searches) =>
      searchLocalDataSource.saveRecentSearches(searches);

  @override
  Future<void> clearRecentSearches() =>
      searchLocalDataSource.clearRecentSearches();
}
