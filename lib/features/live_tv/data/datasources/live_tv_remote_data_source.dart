import 'package:haditv/core/error/api_call_handler.dart';
import 'package:haditv/core/network/api_client.dart';
import 'package:haditv/core/network/api_endpoints.dart';
import 'package:haditv/features/live_tv/data/models/live_channel_model.dart';

class LiveTvRemoteDataSource {
  final ApiClient apiClient;

  LiveTvRemoteDataSource(this.apiClient);

  Future<List<LiveChannelModel>> getLiveChannels() async {
    return safeApiCall<List<LiveChannelModel>>(() async {
      final response = await apiClient.dio.get(ApiEndpoints.live);

      final data = response.data;
      if (data == null) return <LiveChannelModel>[];

      final tvList = data['tv_list'] as List<dynamic>? ?? [];
      final live = data['live'];

      if (live is List) {
        final languageNames = <String, String>{
          for (final item in data['languages'] as List? ?? const [])
            (item['abbr'] as String).toUpperCase():
                (item['main_title'] as String? ?? '').trim().isNotEmpty
                ? (item['main_title'] as String).trim()
                : item['title'] as String? ?? '',
        };
        return [
          for (final item in live)
            LiveChannelModel.fromJson({
              ...Map<String, dynamic>.from(item as Map),
              'languageName':
                  languageNames[(item['lang'] as String?)?.toUpperCase()],
            }),
          for (final item in tvList)
            LiveChannelModel.fromJson(Map<String, dynamic>.from(item as Map)),
        ];
      }

      // Older API responses contained a single live object keyed by channel ID.
      return tvList.map((e) {
        final map = Map<String, dynamic>.from(e as Map);
        if (live is Map && map['id'] == live['id']) {
          for (final key in [
            'live_url1',
            'live_url2',
            'live_url3',
            'live_url4',
          ]) {
            final url = live[key];
            if (url is String && url.trim().isNotEmpty) map[key] = url;
          }
        }

        return LiveChannelModel.fromJson(map);
      }).toList();
    });
  }
}
