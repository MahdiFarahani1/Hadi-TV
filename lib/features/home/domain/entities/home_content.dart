import 'package:equatable/equatable.dart';
import 'package:haditv/features/videos/domain/entities/video.dart';
import 'package:haditv/features/articles/domain/entities/article.dart';

class HomeContent extends Equatable {
  final List<Video> latestVideos;
  final List<Article> latestArticles;

  const HomeContent({required this.latestVideos, required this.latestArticles});

  @override
  List<Object?> get props => [latestVideos, latestArticles];
}
