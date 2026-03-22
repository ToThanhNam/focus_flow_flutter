import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import 'package:focus_flow_flutter/features/task/data/datasources/task_local_data_source.dart';
import 'package:focus_flow_flutter/features/task/domain/entities/task_entity.dart';
import 'package:focus_flow_flutter/features/task/domain/usecases/create_task.dart';
import 'package:focus_flow_flutter/features/task/domain/usecases/delete_task.dart';
import 'package:focus_flow_flutter/features/task/domain/usecases/get_tasks.dart';
import 'package:focus_flow_flutter/features/task/domain/usecases/toggle_subtask.dart';
import 'package:focus_flow_flutter/features/task/domain/usecases/update_task.dart';
import 'package:focus_flow_flutter/features/task/domain/repositories/task_repository.dart';
import 'package:focus_flow_flutter/features/task/presentation/bloc/task_event.dart';
import 'package:focus_flow_flutter/features/task/presentation/bloc/task_state.dart';

class TaskBloc extends Bloc<TaskEvent, TaskState> {
  final GetTasks _getTasks;
  final CreateTask _createTask;
  final UpdateTask _updateTask;
  final DeleteTask _deleteTask;
  final ToggleSubtask _toggleSubtask;
  final TaskLocalDataSource _localDataSource;
  final TaskRepository _taskRepository;

  static const _uuid = Uuid();

  /// Cache the last loaded tasks for optimistic updates
  List<TaskEntity> _cachedTasks = [];

  /// Prevent showing congratulation popup more than once per session
  bool _hasShownCongrats = false;

  TaskBloc({
    required GetTasks getTasks,
    required CreateTask createTask,
    required UpdateTask updateTask,
    required DeleteTask deleteTask,
    required ToggleSubtask toggleSubtask,
    required TaskLocalDataSource localDataSource,
    required TaskRepository taskRepository,
  })  : _getTasks = getTasks,
        _createTask = createTask,
        _updateTask = updateTask,
        _deleteTask = deleteTask,
        _toggleSubtask = toggleSubtask,
        _localDataSource = localDataSource,
        _taskRepository = taskRepository,
        super(TaskInitial()) {
    on<LoadTasks>(_onLoadTasks);
    on<QuickCreateTask>(_onQuickCreateTask);
    on<UpdateTaskEvent>(_onUpdateTask);
    on<DeleteTaskEvent>(_onDeleteTask);
    on<ToggleSubtaskEvent>(_onToggleSubtask);
    on<CompleteTaskEvent>(_onCompleteTask);
    on<CreateSubtaskEvent>(_onCreateSubtask);
  }

  /// Query daily stats from Isar for today's date
  Future<({int completed, int total, int streak})> _queryStats() async {
    final now = DateTime.now();
    final todayStr =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    final completed = await _localDataSource.getCompletedTasksCount(todayStr);
    final total = await _localDataSource.getTotalTasksCount(todayStr);
    final streak = await _localDataSource.getStreakDays();
    return (completed: completed, total: total, streak: streak);
  }

  /// Emit TaskLoaded with current stats
  Future<void> _emitLoaded(Emitter<TaskState> emit) async {
    final stats = await _queryStats();
    emit(TaskLoaded(
      tasks: _cachedTasks,
      completedToday: stats.completed,
      totalToday: stats.total,
      streakDays: stats.streak,
    ));
  }

  Future<void> _onLoadTasks(LoadTasks event, Emitter<TaskState> emit) async {
    emit(TaskLoading());
    final result = await _getTasks(GetTasksParams(dueDate: event.dueDate));
    result.fold(
      (failure) => emit(TaskError(message: failure.message)),
      (tasks) async {
        _cachedTasks = tasks;
      },
    );
    if (state is! TaskError) {
      await _emitLoaded(emit);
    }
  }

  Future<void> _onQuickCreateTask(
      QuickCreateTask event, Emitter<TaskState> emit) async {
    final result = await _createTask(CreateTaskParams(
      uuid: _uuid.v4(),
      title: event.title,
      priority: event.priority,
      estimatedDrops: event.estimatedDrops,
      dueDate: event.dueDate ?? DateTime.now(),
    ));
    result.fold(
      (failure) => emit(TaskError(message: failure.message)),
      (task) {
        _hasShownCongrats = false; // Reset so popup can show again
        // Re-load tasks to get fresh list
        add(const LoadTasks());
      },
    );
  }

  Future<void> _onUpdateTask(
      UpdateTaskEvent event, Emitter<TaskState> emit) async {
    final result = await _updateTask(UpdateTaskParams(
      id: event.taskId,
      title: event.title,
      description: event.description,
      notes: event.notes,
      priority: event.priority,
      status: event.status,
      estimatedDrops: event.estimatedDrops,
      estimatedMinutes: event.estimatedMinutes,
      dueDate: event.dueDate,
      dueTime: event.dueTime,
    ));
    result.fold(
      (failure) => emit(TaskError(message: failure.message)),
      (task) {
        // Re-load to refresh the list
        add(const LoadTasks());
      },
    );
  }

  Future<void> _onDeleteTask(
      DeleteTaskEvent event, Emitter<TaskState> emit) async {
    final result = await _deleteTask(event.taskId);
    result.fold(
      (failure) => emit(TaskError(message: failure.message)),
      (_) {
        emit(TaskDeleted());
        add(const LoadTasks());
      },
    );
  }

  Future<void> _onToggleSubtask(
      ToggleSubtaskEvent event, Emitter<TaskState> emit) async {
    // Optimistic update
    final updatedTasks = _cachedTasks.map((task) {
      if (task.id == event.taskId) {
        return task.copyWith(
          subtasks: task.subtasks.map((st) {
            if (st.id == event.subtaskId) {
              return st.copyWith(isCompleted: event.completed);
            }
            return st;
          }).toList(),
        );
      }
      return task;
    }).toList();
    _cachedTasks = updatedTasks;
    await _emitLoaded(emit);

    // Fire API call
    final result = await _toggleSubtask(ToggleSubtaskParams(
      taskId: event.taskId,
      subtaskId: event.subtaskId,
      completed: event.completed,
    ));
    result.fold(
      (failure) {
        // Revert on failure — reload from server
        add(const LoadTasks());
      },
      (_) {
        // Success — optimistic update was correct
      },
    );
  }

  Future<void> _onCompleteTask(
      CompleteTaskEvent event, Emitter<TaskState> emit) async {
    // Optimistic update: remove task from list immediately
    final updatedTasks =
        _cachedTasks.where((t) => t.id != event.taskId).toList();
    _cachedTasks = updatedTasks;
    emit(TaskCompleted(taskId: event.taskId));
    await _emitLoaded(emit);

    // Check if all today's tasks are now completed
    final stats = await _queryStats();
    if (!_hasShownCongrats && stats.total > 0) {
      // Count remaining pending tasks for today from cached list
      final now = DateTime.now();
      final todayStr =
          '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
      final pendingTodayCount = _cachedTasks
          .where((t) {
            if (t.dueDate == null) return true; // null dueDate defaults to today
            final d = t.dueDate!;
            final taskDate =
                '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
            return taskDate == todayStr;
          })
          .length;

      if (pendingTodayCount == 0) {
        _hasShownCongrats = true;
        emit(AllTasksCompleted(
          completedCount: stats.total, // Use total for both — DB not updated yet
          totalCount: stats.total,
        ));
      }
    }

    // Fire API call to update status to COMPLETED
    final result = await _updateTask(UpdateTaskParams(
      id: event.taskId,
      status: 'COMPLETED',
    ));
    result.fold(
      (failure) {
        // Revert on failure — reload from server
        add(const LoadTasks());
      },
      (_) {
        // Refresh stats after backend confirms
        add(const LoadTasks());
      },
    );
  }

  Future<void> _onCreateSubtask(
      CreateSubtaskEvent event, Emitter<TaskState> emit) async {
    final result = await _taskRepository.createSubtask(
      taskId: event.taskId,
      uuid: _uuid.v4(),
      title: event.title,
    );
    result.fold(
      (failure) => emit(TaskError(message: failure.message)),
      (subtaskEntity) {
        // Optimistic update: immediately add the new subtask to cached tasks
        _cachedTasks = _cachedTasks.map((task) {
          if (task.id == event.taskId) {
            return task.copyWith(
              subtasks: [...task.subtasks, subtaskEntity],
            );
          }
          return task;
        }).toList();
      },
    );
    if (state is! TaskError) {
      await _emitLoaded(emit);
    }
  }
}
