import 'package:flutter_test/flutter_test.dart';
import 'package:tirtamas_task_manager/data/models/paginated_tasks_model.dart';
import 'package:tirtamas_task_manager/data/models/task_model.dart';
import 'package:tirtamas_task_manager/domain/entities/task.dart';

void main() {
  group('PaginatedTasksModel', () {
    test('fromJson parses paginated response correctly', () {
      final result = PaginatedTasksModel.fromJson({
        'data': [
          {
            'id': '1',
            'title': 'Task 1',
            'description': 'Description 1',
            'status': 'pending',
          },
        ],
        'page': 1,
        'limit': 10,
        'total': 25,
        'total_pages': 3,
        'has_more': true,
      });

      expect(result.tasks, hasLength(1));
      expect(result.page, 1);
      expect(result.limit, 10);
      expect(result.total, 25);
      expect(result.totalPages, 3);
      expect(result.hasMore, isTrue);
    });
  });

  group('TaskModel', () {
    test('fromJson parses task correctly', () {
      final task = TaskModel.fromJson({
        'id': '1',
        'title': 'Test Task',
        'description': 'Test Description',
        'status': 'pending',
        'created_at': '2024-01-01T10:00:00.000Z',
        'updated_at': '2024-01-01T11:00:00.000Z',
      });

      expect(task.id, '1');
      expect(task.title, 'Test Task');
      expect(task.description, 'Test Description');
      expect(task.status, TaskStatus.pending);
      expect(task.createdAt, isNotNull);
      expect(task.updatedAt, isNotNull);
    });

    test('toJson serializes task correctly', () {
      const task = TaskModel(
        id: '1',
        title: 'Test Task',
        description: 'Test Description',
        status: TaskStatus.done,
      );

      final json = task.toJson();

      expect(json['id'], '1');
      expect(json['title'], 'Test Task');
      expect(json['description'], 'Test Description');
      expect(json['status'], 'done');
    });
  });
}
