import 'package:dartz/dartz.dart';
import 'package:haditv/core/error/failure.dart';
import 'package:haditv/features/articles/domain/entities/article.dart';
import 'package:haditv/features/videos/domain/entities/video.dart';

typedef SearchResults = ({List<Video> videos, List<Article> articles});

abstract class SearchRepository {
  Future<Either<Failure, SearchResults>> performSearch(
    String query, {
    bool Function()? shouldContinue,
  });
  List<String> getRecentSearches();
  Future<void> saveRecentSearches(List<String> searches);
  Future<void> clearRecentSearches();
}
