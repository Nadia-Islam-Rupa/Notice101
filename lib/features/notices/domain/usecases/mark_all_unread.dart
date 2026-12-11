import 'package:notice101/features/notices/domain/repositories/notice_repository.dart';

/// Marks all notices as unread.
class MarkAllUnread {
  const MarkAllUnread(this._repository);

  final NoticeRepository _repository;

  Future<int> call() {
    return _repository.markAllUnread();
  }
}
