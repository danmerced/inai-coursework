import 'package:flutter/foundation.dart';
import '../data/local_chat_repository.dart';
import '../domain/models/deadline_model.dart';

class DeadlineController extends ChangeNotifier {
  DeadlineController(this._repository);

  final LocalChatRepository _repository;

  List<StudyDeadline> get allDeadlines {
    final list = List<StudyDeadline>.from(_repository.deadlines);
    list.sort((a, b) {
      if (a.isCompleted != b.isCompleted) {
        return a.isCompleted ? 1 : -1;
      }
      return a.dueDate.compareTo(b.dueDate);
    });
    return list;
  }

  int get totalCount => _repository.deadlines.length;

  int get completedCount =>
      _repository.deadlines.where((d) => d.isCompleted).length;

  int get pendingCount => totalCount - completedCount;

  double get progress => totalCount == 0 ? 0.0 : completedCount / totalCount;

  void toggleComplete(String id) {
    final idx = _repository.deadlines.indexWhere((d) => d.id == id);
    if (idx == -1) return;
    final item = _repository.deadlines[idx];
    _repository.deadlines[idx] = item.copyWith(isCompleted: !item.isCompleted);
    notifyListeners();
  }

  void addDeadline({
    required String title,
    required String subject,
    required DateTime dueDate,
    required DeadlinePriority priority,
    String? chatId,
  }) {
    final task = StudyDeadline(
      id: 'd_${DateTime.now().millisecondsSinceEpoch}',
      title: title.trim(),
      subject: subject.trim(),
      dueDate: dueDate,
      priority: priority,
      chatId: chatId,
    );
    _repository.deadlines.insert(0, task);
    notifyListeners();
  }

  void deleteDeadline(String id) {
    _repository.deadlines.removeWhere((d) => d.id == id);
    notifyListeners();
  }
}
