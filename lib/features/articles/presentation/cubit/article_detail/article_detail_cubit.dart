import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:haditv/features/articles/domain/entities/article.dart';
import 'package:haditv/features/articles/domain/usecases/get_articles_usecase.dart';
import 'package:haditv/features/articles/domain/usecases/get_article_content_usecase.dart';
import 'article_detail_state.dart';

class ArticleDetailCubit extends Cubit<ArticleDetailState> {
  final GetArticlesUseCase getArticlesUseCase;
  final GetArticleContentUseCase getArticleContentUseCase;

  ArticleDetailCubit({
    required this.getArticlesUseCase,
    required this.getArticleContentUseCase,
  }) : super(const ArticleDetailInitial());

  Future<void> loadArticle(Article article) => loadArticleById(article.id);

  Future<void> loadArticleById(int id) async {
    emit(const ArticleDetailLoading());

    final contentResult = await getArticleContentUseCase(id);
    final relatedResult = await getArticlesUseCase();
    if (isClosed) return;

    contentResult.fold((failure) => emit(ArticleDetailError(failure.message)), (
      fullContent,
    ) {
      relatedResult.fold(
        (failure) => emit(ArticleDetailError(failure.message)),
        (articles) {
          final related = articles.where((a) => a.id != id).toList();
          emit(
            ArticleDetailLoaded(article: fullContent, relatedArticles: related),
          );
        },
      );
    });
  }
}
