import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:haditv/features/live_tv/domain/entities/live_channel.dart';
import 'package:haditv/features/live_tv/domain/usecases/get_live_channels_usecase.dart';
import 'live_tv_state.dart';

class LiveTvCubit extends Cubit<LiveTvState> {
  final GetLiveChannelsUseCase getLiveChannelsUseCase;
  final String languageCode;
  LiveChannel? _requestedChannel;
  int _loadVersion = 0;

  LiveTvCubit(this.getLiveChannelsUseCase, {this.languageCode = ''})
    : super(const LiveTvInitial());

  Future<void> loadChannels({LiveChannel? initialChannel}) async {
    _requestedChannel = initialChannel ?? _requestedChannel;
    final version = ++_loadVersion;
    emit(const LiveTvLoading());
    final result = await getLiveChannelsUseCase();
    if (isClosed || version != _loadVersion) return;

    result.fold((failure) => emit(LiveTvError(failure.message)), (channels) {
      if (channels.isEmpty) {
        emit(const LiveTvError('No live channels available right now.'));
        return;
      }

      final language = languageCode.trim().toUpperCase();
      final selected =
          channels
              .where((c) => c.selectionKey == _requestedChannel?.selectionKey)
              .firstOrNull ??
          channels
              .where((c) => c.isLive && c.languageCode == language)
              .firstOrNull ??
          channels.where((c) => c.isLive).firstOrNull ??
          channels.first;

      emit(LiveTvLoaded(channels: channels, selectedChannel: selected));
    });
  }

  /// Switch to a different channel. Resets the URL index to 0.
  void selectChannel(LiveChannel channel) {
    if (state is LiveTvLoaded) {
      final current = state as LiveTvLoaded;
      emit(current.copyWith(selectedChannel: channel));
    }
  }

  /// Switch to a different stream URL within the currently selected channel.
  void selectUrl(int urlIndex) {
    if (state is LiveTvLoaded) {
      final current = state as LiveTvLoaded;
      if (urlIndex >= 0 &&
          urlIndex < current.selectedChannel.streamUrls.length) {
        emit(current.copyWith(selectedUrlIndex: urlIndex));
      }
    }
  }
}
