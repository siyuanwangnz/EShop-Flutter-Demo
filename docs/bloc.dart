// domain
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

abstract interface class Repository {
  Future<List<Entity>> getList();
  Future<void> add(Entity entity);
  Future<void> remove(Entity entity);
}

class Entity extends Equatable {
  const Entity({required this.a, required this.b});
  final int a;
  final int b;

  @override
  List<Object?> get props => [a, b];
}

// data
class RepositoryImpl implements Repository {
  final List<Entity> _list = [];

  @override
  Future<List<Entity>> getList() async {
    await Future<void>.delayed(const Duration(seconds: 1));
    return _list;
  }

  @override
  Future<void> add(Entity entity) async {
    await Future<void>.delayed(const Duration(seconds: 1));
    _list.add(entity);
  }

  @override
  Future<void> remove(Entity entity) async {
    await Future<void>.delayed(const Duration(seconds: 1));
    _list.removeWhere((e) => e == entity);
  }
}

// bloc
sealed class EntityEvent extends Equatable {
  const EntityEvent();

  @override
  List<Object?> get props => [];
}

class AddEvent extends EntityEvent {
  const AddEvent({required this.entity});
  final Entity entity;

  @override
  List<Object?> get props => [entity];
}

class RemoveEvent extends EntityEvent {
  const RemoveEvent({required this.entity});
  final Entity entity;

  @override
  List<Object?> get props => [entity];
}

enum EntityStatus { init, loading, success, failure }

class EntityState extends Equatable {
  const EntityState({
    required this.status,
    required this.list,
    required this.message,
    required this.error,
  });
  final EntityStatus status;
  final List<Entity> list;
  final String message;
  final Error error;

  EntityState copyWith({
    EntityStatus? status,
    List<Entity>? list,
    String? message,
    Error? error,
  }) {
    return EntityState(
      status: status ?? this.status,
      list: list ?? this.list,
      message: message ?? this.message,
      error: error ?? this.error,
    );
  }

  @override
  List<Object?> get props => [status, list, message, error];
}

class EntityBloc extends Bloc<EntityEvent, EntityState> {
  EntityBloc()
    : super(
        EntityState(
          status: EntityStatus.init,
          list: [],
          message: '',
          error: Error(),
        ),
      ) {
    on<AddEvent>(_add);
    on<RemoveEvent>(_remove);
  }
  final Repository _repository = RepositoryImpl();

  Future<void> _add(AddEvent event, Emitter<EntityState> emit) async {
    emit(
      state.copyWith(status: EntityStatus.loading, message: 'Adding entity...'),
    );

    await _repository.add(event.entity);

    emit(
      state.copyWith(
        status: EntityStatus.success,
        message: 'Entity added successfully.',
      ),
    );
  }

  Future<void> _remove(RemoveEvent event, Emitter<EntityState> emit) async {
    emit(
      state.copyWith(
        status: EntityStatus.loading,
        message: 'Removing entity...',
      ),
    );

    await _repository.remove(event.entity);

    emit(
      state.copyWith(
        status: EntityStatus.success,
        message: 'Entity removed successfully.',
      ),
    );
  }
}

// View
class MyView extends StatelessWidget {
  const MyView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => EntityBloc(),
      child: BlocBuilder<EntityBloc, EntityState>(
        buildWhen: (previous, current) => previous.status != current.status,
        builder: (context, state) {
          return Column(
            children: [
              Text('Status: ${state.status}'),
              Text('Message: ${state.message}'),
              FilledButton(
                onPressed: () {
                  context.read<EntityBloc>().add(
                    AddEvent(entity: Entity(a: 1, b: 2)),
                  );
                },
                child: const Text('Add Entity'),
              ),
              FilledButton(
                onPressed: () {
                  context.read<EntityBloc>().add(
                    RemoveEvent(entity: Entity(a: 1, b: 2)),
                  );
                },
                child: const Text('Remove Entity'),
              ),
            ],
          );
        },
      ),
    );
  }
}
