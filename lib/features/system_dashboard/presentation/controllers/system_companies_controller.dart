import 'dart:async';
import 'package:get/get.dart';
import '../../../companies/domain/entities/company.dart';
import '../../../companies/domain/usecases/company_usecases.dart';
import '../../../../core/base/view_state.dart';
import '../../../../core/base/ui_event.dart';
import '../../../../routes/app_routes.dart';

class SystemCompaniesController extends GetxController {
  final GetAllCompaniesUseCase _getAllCompanies;
  final CreateCompanyUseCase _createCompany;
  final UpdateCompanyUseCase _updateCompany;
  final DeleteCompanyUseCase _deleteCompany;

  SystemCompaniesController({
    required GetAllCompaniesUseCase getAllCompanies,
    required CreateCompanyUseCase createCompany,
    required UpdateCompanyUseCase updateCompany,
    required DeleteCompanyUseCase deleteCompany,
  })  : _getAllCompanies = getAllCompanies,
        _createCompany = createCompany,
        _updateCompany = updateCompany,
        _deleteCompany = deleteCompany;

  // ── State ─────────────────────────────────────────────────────────────────
  final state = Rx<ViewState<List<Company>>>(const Initial());
  final isSaving = false.obs;

  bool get isLoading => state.value is Loading<List<Company>>;

  // ── UIEvent stream ────────────────────────────────────────────────────────
  final _eventController = StreamController<UIEvent>.broadcast();
  Stream<UIEvent> get events => _eventController.stream;

  // ── Lifecycle ─────────────────────────────────────────────────────────────
  @override
  void onInit() {
    super.onInit();
    fetchCompanies();
  }

  @override
  void onClose() {
    _eventController.close();
    super.onClose();
  }
  // ── Queries ───────────────────────────────────────────────────────────────

  final RxString _searchQuery = ''.obs;

  void onSearchChanged(String query) {
    _searchQuery.value = query.trim().toLowerCase();
  }

  // Expose list for easy Obx access
  List<Company> get companies {
    if (state.value is Success<List<Company>>) {
      final all = (state.value as Success<List<Company>>).data;
      if (_searchQuery.value.isEmpty) return all;
      return all.where((c) {
        final nameMatches = c.name?.toLowerCase().contains(_searchQuery.value) ?? false;
        final taxIdMatches = c.taxId?.toLowerCase().contains(_searchQuery.value) ?? false;
        return nameMatches || taxIdMatches;
      }).toList();
    }
    return [];
  }

  Future<void> fetchCompanies() async {
    state.value = const Loading();
    final result = await _getAllCompanies();
    result.fold(
      (failure) {
        state.value = Error(failure);
        _eventController.add(ErrorEvent(failure));
      },
      (data) => state.value = Success(data),
    );
  }

  // ── Navigation (intentional side-effects, kept in controller) ────────────

  void navigateToAddCompany() =>
      _eventController.add(const NavigateTo(Routes.SYSTEM_COMPANY_FORM));

  void navigateToEditCompany(Company company) => _eventController.add(
        NavigateTo(Routes.SYSTEM_COMPANY_FORM, arguments: {'company': company}),
      );

  void navigateToCompanyOperations(Company company) => _eventController.add(
        NavigateTo(
          '/system-dashboard/company-operations',
          arguments: {'company': company},
        ),
      );

  // ── Commands ──────────────────────────────────────────────────────────────

  Future<void> deleteCompany(int id) async {
    final result = await _deleteCompany(id);
    result.fold(
      (failure) => _eventController.add(ErrorEvent(failure)),
      (_) {
        _eventController.add(const ShowSnackbar(
          title: 'Success',
          message: 'Company deleted successfully',
        ));
        // Optimistic update
        if (state.value is Success<List<Company>>) {
          final updated = List<Company>.from(companies)
            ..removeWhere((c) => c.id == id);
          state.value = Success(updated);
        }
      },
    );
  }

  Future<void> createCompany(Company company) async {
    isSaving.value = true;
    final result = await _createCompany(company);
    result.fold(
      (failure) => _eventController.add(ErrorEvent(failure)),
      (created) {
        if (state.value is Success<List<Company>>) {
          state.value = Success([...companies, created]);
        }
        _eventController.add(const PopEvent());
        _eventController.add(const ShowSnackbar(
          title: 'Success',
          message: 'Company created successfully',
        ));
      },
    );
    isSaving.value = false;
  }

  Future<void> updateCompany(Company company) async {
    isSaving.value = true;
    final result = await _updateCompany(company);
    result.fold(
      (failure) => _eventController.add(ErrorEvent(failure)),
      (_) {
        if (state.value is Success<List<Company>>) {
          final updated = companies.map((c) => c.id == company.id ? company : c).toList();
          state.value = Success(updated);
        }
        _eventController.add(const PopEvent());
        _eventController.add(const ShowSnackbar(
          title: 'Success',
          message: 'Company updated successfully',
        ));
      },
    );
    isSaving.value = false;
  }
}
