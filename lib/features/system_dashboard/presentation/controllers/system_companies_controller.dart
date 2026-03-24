import 'package:get/get.dart';
import '../../../companies/domain/entities/company.dart';
import '../../../companies/domain/repositories/companies_repository.dart';
import '../../../../routes/app_routes.dart';

class SystemCompaniesController extends GetxController {
  final ICompanyRepository repository;
  
  SystemCompaniesController({required this.repository});
  
  final companies = <Company>[].obs;
  final isLoading = false.obs;
  final isSaving = false.obs;
  final String _searchQuery = '';
  
  @override
  void onInit() {
    super.onInit();
    fetchCompanies();
  }
  
  void onSearchChanged(String query) {
    if (query.trim() != _searchQuery) {
      fetchCompanies(search: query.trim());
    }
  }
  
  Future<void> fetchCompanies({String search = ''}) async {
    isLoading.value = true;
    final result = await repository.getAllCompanies(search: search);
    result.fold(
      (failure) {
        Get.snackbar('Error', failure.message, snackPosition: SnackPosition.BOTTOM);
      },
      (data) {
        companies.assignAll(data);
      }
    );
    isLoading.value = false;
  }
  
  void navigateToAddCompany() {
    Get.toNamed(Routes.SYSTEM_COMPANY_FORM);
  }
  
  void navigateToEditCompany(Company company) {
    Get.toNamed(Routes.SYSTEM_COMPANY_FORM, arguments: {'company': company});
  }
  
  void navigateToCompanyOperations(Company company) {
    // Task 2: Implement operations screen
    Get.toNamed('/system-dashboard/company-operations', arguments: {'company': company});
  }
  
  Future<void> deleteCompany(int id) async {
    final result = await repository.deleteCompany(id);
    result.fold(
      (failure) {
        Get.snackbar('Error', failure.message, snackPosition: SnackPosition.BOTTOM);
      },
      (success) {
        Get.snackbar('Success', 'Company deleted successfully', snackPosition: SnackPosition.BOTTOM);
        companies.removeWhere((c) => c.id == id);
      }
    );
  }

  Future<void> createCompany(Company company) async {
    isSaving.value = true;
    final result = await repository.createCompany(company);
    result.fold(
      (failure) => Get.snackbar('Error', failure.message, snackPosition: SnackPosition.BOTTOM),
      (data) {
        companies.add(data);
        Get.back();
        Get.snackbar('Success', 'Company created successfully', snackPosition: SnackPosition.BOTTOM);
      }
    );
    isSaving.value = false;
  }

  Future<void> updateCompany(Company company) async {
    isSaving.value = true;
    final result = await repository.updateMyCompany(company); // Note: Uses existing update endpoint
    result.fold(
      (failure) => Get.snackbar('Error', failure.message, snackPosition: SnackPosition.BOTTOM),
      (_) {
        final index = companies.indexWhere((c) => c.id == company.id);
        if (index != -1) companies[index] = company;
        Get.back();
        Get.snackbar('Success', 'Company updated successfully', snackPosition: SnackPosition.BOTTOM);
      }
    );
    isSaving.value = false;
  }
}
