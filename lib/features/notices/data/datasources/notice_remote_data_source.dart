import 'package:dio/dio.dart';
import 'package:notice101/core/error/app_exception.dart';
import 'package:notice101/features/notices/data/models/notice_model.dart';

typedef RemoteNoticeResponse = ({
  DateTime serverTime,
  List<NoticeModel> notices,
});

abstract interface class NoticeRemoteDataSource {
  Future<RemoteNoticeResponse> getNotices({bool unreadOnly = false});

  Future<void> markNoticeRead(String id);

  Future<void> markNoticeUnread(String id);

  Future<int> markAllRead();

  Future<int> markAllUnread();
}

/// Remote data source backed by [Dio] (wired to the Mock API interceptor).
class NoticeRemoteDataSourceImpl implements NoticeRemoteDataSource {
  const NoticeRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<RemoteNoticeResponse> getNotices({bool unreadOnly = false}) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/notices',
        queryParameters: unreadOnly ? {'filter': 'unread'} : null,
      );
      final data = response.data;
      if (data == null || data['notices'] is! List) {
        throw const DataParsingException('Invalid notices payload.');
      }

      final rawServerTime = data['server_time'];
      final serverTime = rawServerTime is String
          ? (DateTime.tryParse(rawServerTime) ?? DateTime.now())
          : DateTime.now();

      final rawList = data['notices'] as List<dynamic>;
      final models = rawList
          .map(
            (item) =>
                NoticeModel.fromJson(Map<String, dynamic>.from(item as Map)),
          )
          .toList();
      return (serverTime: serverTime, notices: models);
    } on DioException catch (e) {
      throw NetworkException(
        e.message ?? 'Failed to load notices.',
        statusCode: e.response?.statusCode,
        cause: e,
      );
    } on AppException {
      rethrow;
    } catch (e) {
      throw DataParsingException('Failed to parse notices.', e);
    }
  }

  @override
  Future<void> markNoticeRead(String id) async {
    try {
      await _dio.post<Map<String, dynamic>>('/notices/$id/read');
    } on DioException catch (e) {
      throw NetworkException(
        e.message ?? 'Failed to mark notice as read.',
        statusCode: e.response?.statusCode,
        cause: e,
      );
    }
  }

  @override
  Future<void> markNoticeUnread(String id) async {
    try {
      await _dio.post<Map<String, dynamic>>('/notices/$id/unread');
    } on DioException catch (e) {
      throw NetworkException(
        e.message ?? 'Failed to mark notice as unread.',
        statusCode: e.response?.statusCode,
        cause: e,
      );
    }
  }

  @override
  Future<int> markAllRead() {
    return _markAll('/notices/read-all', 'Failed to mark all notices as read.');
  }

  @override
  Future<int> markAllUnread() {
    return _markAll(
      '/notices/unread-all',
      'Failed to mark all notices as unread.',
    );
  }

  Future<int> _markAll(String path, String fallbackMessage) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(path);
      final updated = response.data?['updated'];
      return updated is int ? updated : 0;
    } on DioException catch (e) {
      throw NetworkException(
        e.message ?? fallbackMessage,
        statusCode: e.response?.statusCode,
        cause: e,
      );
    }
  }
}
