import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:domain/domain.dart';
import 'package:use_cases/use_cases.dart';

import '../notice.dart';
import 'shopping_lists_event.dart';
import 'shopping_lists_state.dart';

/// Isti Bloc radi nad laznim repozitorijumom i nad serverom.
/// Pravilo se prvo proveri lokalno (ista poruka kao sa servera), pa se akcija
/// salje kroz port. Kada server odbije poziv, Bloc prikaze razlog i ponovo
/// ucita podatke, jer je neko drugi verovatno vec promenio listu.
class ShoppingListsBloc extends Bloc<ShoppingListsEvent, ShoppingListsState> {
  ShoppingListsBloc({
    required this.feed,
    required this.repository,
    required this.currentUser,
  }) : super(const ListsLoading()) {
    on<ListsRequested>(_onListsRequested);
    on<ListsArrived>(_onListsArrived);
    on<RejectionAcknowledged>(
      (event, emit) => feed.acknowledge(event.operationKey),
    );
    on<ListCreated>(_onListCreated);
    on<ListStatusChanged>(_onListStatusChanged);
    on<ItemAdded>(_onItemAdded);
    on<ItemBoughtToggled>(_onItemBoughtToggled);
    on<PriceReported>(_onPriceReported);
  }

  final ShoppingListFeed feed;
  final ShoppingListRepository repository;
  final UserId currentUser;
  StreamSubscription<ListsSnapshot>? _arrivals;

  Future<void> _onListsRequested(
    ListsRequested event,
    Emitter<ShoppingListsState> emit,
  ) async {
    _arrivals ??= feed.watch().listen(
      (snapshot) => add(ListsArrived(snapshot)),
    );
    if (state is ListsFailure) emit(const ListsLoading());
    await _refresh(emit);
  }

  void _onListsArrived(ListsArrived event, Emitter<ShoppingListsState> emit) {
    final current = state;
    final snapshot = event.snapshot;
    final shown = _currentData();
    final refreshed =
        shown != null && snapshot.refreshedAt.isAfter(shown.refreshedAt);
    _show(
      emit,
      _Data(
        lists: snapshot.lists,
        catalog: snapshot.catalog,
        refreshedAt: snapshot.refreshedAt,
        refreshFailure: switch (current) {
          ListsFailure(:final notice) => notice,
          _ => refreshed ? null : shown?.refreshFailure,
        },
        pending: snapshot.pending,
        rejections: snapshot.rejections,
      ),
    );
  }

  Future<void> _onListCreated(
    ListCreated event,
    Emitter<ShoppingListsState> emit,
  ) async {
    final data = _currentData();
    if (data == null) return;

    final check = createList(
      id: ShoppingListId('nova'),
      name: event.name,
      owner: currentUser,
    );
    if (check case Failure(:final error)) {
      _show(emit, data, error: error);
      return;
    }
    await _send(emit, () => repository.newList(event.name));
  }

  Future<void> _onListStatusChanged(
    ListStatusChanged event,
    Emitter<ShoppingListsState> emit,
  ) async {
    await _change(
      emit,
      event.listId,
      check: (list) => changeStatus(list, event.status, currentUser),
      send: () => repository.moveTo(event.listId, event.status),
    );
  }

  Future<void> _onItemAdded(
    ItemAdded event,
    Emitter<ShoppingListsState> emit,
  ) async {
    await _change(
      emit,
      event.listId,
      check: (list) => addItem(
        list: list,
        product: event.product,
        quantity: event.quantity,
        by: currentUser,
      ),
      send: () =>
          repository.addProduct(event.listId, event.product.id, event.quantity),
    );
  }

  Future<void> _onItemBoughtToggled(
    ItemBoughtToggled event,
    Emitter<ShoppingListsState> emit,
  ) async {
    final current = _currentData()?.lists
        .where((candidate) => candidate.id == event.listId)
        .firstOrNull;
    final item = current?.items
        .where((candidate) => candidate.product.id == event.productId)
        .firstOrNull;
    final bought = !(item?.bought ?? false);
    await _change(
      emit,
      event.listId,
      check: (list) => setBought(
        list: list,
        productId: event.productId,
        bought: bought,
        by: currentUser,
      ),
      send: () => repository.markBought(event.listId, event.productId, bought),
    );
  }

  Future<void> _onPriceReported(
    PriceReported event,
    Emitter<ShoppingListsState> emit,
  ) async {
    final data = _currentData();
    if (data == null) return;

    final check = reportPrice(
      id: PriceEntryId('nova'),
      product: event.product,
      store: event.store,
      price: event.price,
      now: DateTime.now(),
    );
    if (check case Failure(:final error)) {
      _show(emit, data, error: error);
      return;
    }
    try {
      final result = await repository.sendPriceReport(
        productId: event.product.id,
        storeId: event.store.id,
        price: event.price,
      );
      switch (result) {
        case Success():
          _announce(emit, notice: Notice.priceReported);
        case Failure(:final error):
          _announce(emit, error: error);
          await _refresh(emit);
      }
    } catch (error) {
      await _handleFailure(emit, error);
    }
  }

  Future<void> _change(
    Emitter<ShoppingListsState> emit,
    ShoppingListId listId, {
    required Result<ShoppingList> Function(ShoppingList list) check,
    required Future<Result<ShoppingList>> Function() send,
  }) async {
    final data = _currentData();
    if (data == null) return;

    final list = data.lists
        .where((candidate) => candidate.id == listId)
        .firstOrNull;
    if (list == null) return;

    if (check(list) case Failure(:final error)) {
      _show(emit, data, error: error);
      return;
    }
    await _send(emit, send);
  }

  Future<void> _send(
    Emitter<ShoppingListsState> emit,
    Future<Result<ShoppingList>> Function() send,
  ) async {
    try {
      switch (await send()) {
        case Success():
          if (_currentData()?.refreshFailure != null) await _refresh(emit);
        case Failure(:final error):
          _announce(emit, error: error);
          await _refresh(emit);
      }
    } catch (error) {
      await _handleFailure(emit, error);
    }
  }

  /// Odbijen poziv bez poznatog koda: opsta poruka i sveži podaci.
  /// Nedostupan server: podaci ostaju, uz poruku.
  Future<void> _handleFailure(
    Emitter<ShoppingListsState> emit,
    Object error,
  ) async {
    final notice = noticeOf(error);
    _announce(emit, notice: notice);
    if (notice == Notice.refused) await _refresh(emit);
  }

  Future<void> _refresh(Emitter<ShoppingListsState> emit) async {
    Notice? failure;
    try {
      await feed.refresh();
    } catch (error) {
      failure = noticeOf(error);
    }
    final data = _currentData();
    if (data != null) {
      _show(emit, data.withRefreshFailure(failure));
    } else if (failure != null) {
      emit(ListsFailure(failure));
    }
  }

  void _announce(
    Emitter<ShoppingListsState> emit, {
    DomainError? error,
    Notice? notice,
  }) {
    final data = _currentData();
    if (data != null) _show(emit, data, error: error, notice: notice);
  }

  void _show(
    Emitter<ShoppingListsState> emit,
    _Data data, {
    DomainError? error,
    Notice? notice,
  }) {
    if (error != null || notice != null) {
      emit(data.toState(error: error, notice: notice));
    }
    emit(data.toState());
  }

  _Data? _currentData() => switch (state) {
    ListsLoaded(
      :final lists,
      :final catalog,
      :final refreshedAt,
      :final refreshFailure,
      :final pending,
      :final rejections,
    ) =>
      _Data(
        lists: lists,
        catalog: catalog,
        refreshedAt: refreshedAt,
        refreshFailure: refreshFailure,
        pending: pending,
        rejections: rejections,
      ),
    ListsEmpty(
      :final catalog,
      :final refreshedAt,
      :final refreshFailure,
      :final pending,
      :final rejections,
    ) =>
      _Data(
        lists: const [],
        catalog: catalog,
        refreshedAt: refreshedAt,
        refreshFailure: refreshFailure,
        pending: pending,
        rejections: rejections,
      ),
    ListsLoading() || ListsFailure() => null,
  };

  @override
  Future<void> close() async {
    await _arrivals?.cancel();
    return super.close();
  }
}

class _Data {
  const _Data({
    required this.lists,
    required this.catalog,
    required this.refreshedAt,
    this.refreshFailure,
    this.pending = const [],
    this.rejections = const [],
  });

  final List<ShoppingList> lists;
  final Catalog catalog;
  final DateTime refreshedAt;
  final Notice? refreshFailure;
  final List<ListOperation> pending;
  final List<RejectedOperation> rejections;

  _Data withRefreshFailure(Notice? failure) => _Data(
    lists: lists,
    catalog: catalog,
    refreshedAt: refreshedAt,
    refreshFailure: failure,
    pending: pending,
    rejections: rejections,
  );

  ShoppingListsState toState({DomainError? error, Notice? notice}) {
    if (lists.isEmpty) {
      return ListsEmpty(
        catalog,
        refreshedAt: refreshedAt,
        refreshFailure: refreshFailure,
        pending: pending,
        rejections: rejections,
        error: error,
        notice: notice,
      );
    }
    return ListsLoaded(
      lists: lists,
      catalog: catalog,
      refreshedAt: refreshedAt,
      refreshFailure: refreshFailure,
      pending: pending,
      rejections: rejections,
      error: error,
      notice: notice,
    );
  }
}
