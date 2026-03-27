import 'dart:async';
import 'package:get/get.dart';
import '../../../../core/base/view_state.dart';
import '../../../../core/base/ui_event.dart';
import '../../domain/entities/branch.dart';
import '../../domain/usecases/get_branches_usecase.dart';
import '../../domain/usecases/get_branch_by_id_usecase.dart';
import '../../domain/usecases/create_branch_usecase.dart';
import '../../domain/usecases/update_branch_usecase.dart';
import '../../domain/usecases/delete_branch_usecase.dart';
import '../../../../core/usecases/usecase.dart';

class BranchesController extends GetxController {
  final GetBranchesUseCase _getBranches;
  final GetBranchByIdUseCase _getBranchById;
  final CreateBranchUseCase _createBranch;
  final UpdateBranchUseCase _updateBranch;
  final DeleteBranchUseCase _deleteBranch;

  BranchesController({
    required GetBranchesUseCase getBranches,
    required GetBranchByIdUseCase getBranchById,
    required CreateBranchUseCase createBranch,
    required UpdateBranchUseCase updateBranch,
    required DeleteBranchUseCase deleteBranch,
  })  : _getBranches = getBranches,
        _getBranchById = getBranchById,
        _createBranch = createBranch,
        _updateBranch = updateBranch,
        _deleteBranch = deleteBranch;

  // ── State ─────────────────────────────────────────────────────────────────
  final state = Rx<ViewState<List<Branch>>>(const Initial());
  final operationState = Rx<ViewState<void>>(const Initial());

  // ── UIEvent stream ────────────────────────────────────────────────────────
  final _eventController = StreamController<UIEvent>.broadcast();
  Stream<UIEvent> get events => _eventController.stream;

  @override
  void onInit() {
    super.onInit();
    fetchBranches();
  }

  @override
  void onClose() {
    _eventController.close();
    super.onClose();
  }

  // ── Queries ───────────────────────────────────────────────────────────────
  Future<void> fetchBranches() async {
    state.value = const Loading();
    final result = await _getBranches(NoParams());
    result.fold(
      (failure) {
        state.value = Error(failure);
        _eventController.add(ErrorEvent(failure));
      },
      (branches) {
        state.value = Success(branches);
      },
    );
  }

  Future<Branch?> fetchBranchById(int id) async {
    Branch? branch;
    operationState.value = const Loading();
    final result = await _getBranchById(id);
    result.fold(
      (failure) {
        operationState.value = Error(failure);
        _eventController.add(ErrorEvent(failure));
      },
      (b) {
        operationState.value = const Success(null);
        branch = b;
      },
    );
    return branch;
  }

  // ── Commands ──────────────────────────────────────────────────────────────
  Future<void> createBranch(Branch branch) async {
    operationState.value = const Loading();
    final result = await _createBranch(branch);
    result.fold(
      (failure) {
        operationState.value = Error(failure);
        _eventController.add(ErrorEvent(failure));
      },
      (_) {
        operationState.value = const Success(null);
        _eventController.add(const ShowSnackbar(
          title: 'Success',
          message: 'Branch created successfully',
          backgroundColor: null,
          textColor: null,
        ));
        _eventController.add(PopEvent());
        fetchBranches();
      },
    );
  }

  Future<void> updateBranch(Branch branch) async {
    operationState.value = const Loading();
    final result = await _updateBranch(branch);
    result.fold(
      (failure) {
        operationState.value = Error(failure);
        _eventController.add(ErrorEvent(failure));
      },
      (_) {
        operationState.value = const Success(null);
        _eventController.add(const ShowSnackbar(
          title: 'Success',
          message: 'Branch updated successfully',
          backgroundColor: null,
          textColor: null,
        ));
        _eventController.add(PopEvent());
        fetchBranches();
      },
    );
  }

  Future<void> deleteBranch(int id) async {
    operationState.value = const Loading();
    final result = await _deleteBranch(id);
    result.fold(
      (failure) {
        operationState.value = Error(failure);
        _eventController.add(ErrorEvent(failure));
      },
      (_) {
        operationState.value = const Success(null);
        _eventController.add(const ShowSnackbar(
          title: 'Success',
          message: 'Branch deleted successfully',
          backgroundColor: null,
          textColor: null,
        ));
        fetchBranches();
      },
    );
  }
}
