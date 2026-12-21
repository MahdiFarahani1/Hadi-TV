import 'package:haditv/features/home/domain/entities/home_content.dart';

abstract class HomeState {
  const HomeState();
}

class HomeInitial extends HomeState {
  const HomeInitial();
}

class HomeLoading extends HomeState {
  const HomeLoading();
}

class HomeLoaded extends HomeState {
  final HomeContent content;

  const HomeLoaded(this.content);
}

class HomeError extends HomeState {
  final String message;
  const HomeError(this.message);
}
