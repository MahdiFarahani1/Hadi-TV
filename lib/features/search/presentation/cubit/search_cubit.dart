import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:haditv/features/search/domain/repositories/search_repository.dart';
import 'package:haditv/features/search/domain/usecases/perform_global_search_usecase.dart';
import 'search_state.dart';

class SearchCubit extends Cubit<SearchState> {
  final PerformGlobalSearchUseCase performGlobalSearchUseCase;
  final SearchRepository searchRepository;
  int _request = 0;

  SearchCubit({
    required this.performGlobalSearchUseCase,
    required this.searchRepository,
  }) : super(SearchInitial(searchRepository.getRecentSearches()));

  void loadRecents() {
    _request++;
    emit(SearchInitial(searchRepository.getRecentSearches()));
  }

  Future<void> performSearch(String query) async {
    query = query.trim();
    if (query.isEmpty) {
      loadRecents();
      return;
    }

    emit(const SearchLoading());
    final request = ++_request;
    bool isCurrent() => !isClosed && request == _request;
    final result = await performGlobalSearchUseCase(
      query,
      shouldContinue: isCurrent,
    );
    if (!isCurrent()) return;

    await result.fold<Future<void>>(
      (failure) async => emit(SearchError(failure.message)),
      (results) async {
        final recents = [...searchRepository.getRecentSearches()];
        if (!recents.contains(query)) {
          recents.insert(0, query);
          if (recents.length > 8) {
            recents.removeLast();
          }
          await searchRepository.saveRecentSearches(recents);
        }

        if (!isCurrent()) return;
        emit(
          SearchLoaded(
            query: query,
            videos: results.videos,
            articles: results.articles,
            recentSearches: recents,
          ),
        );
      },
    );
  }

  Future<void> clearRecents() async {
    await searchRepository.clearRecentSearches();
    if (isClosed) return;
    if (state is SearchInitial) {
      emit(const SearchInitial([]));
    } else if (state is SearchLoaded) {
      final current = state as SearchLoaded;
      emit(
        SearchLoaded(
          query: current.query,
          videos: current.videos,
          articles: current.articles,
          recentSearches: const [],
        ),
      );
    }
  }
}
