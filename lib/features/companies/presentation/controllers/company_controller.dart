import 'package:get/get.dart';
import '../../domain/entities/company.dart';
import '../../domain/usecases/company_usecases.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../../core/utils/error_handler.dart';
import '../../../../core/error/failures.dart';
import '../../../../shared/models/dashboard_tab.dart';

class CompanyController extends GetxController {
  final GetMyCompanyUseCase getMyCompanyUseCase;
  final CreateCompanyUseCase createCompanyUseCase;
  final UpdateCompanyUseCase updateCompanyUseCase;

  CompanyController({
    required this.getMyCompanyUseCase,
    required this.createCompanyUseCase,
    required this.updateCompanyUseCase,
  });

  final Rx<Company?> myCompany = Rx<Company?>(null);
  final isFetching = false.obs;
  final isSaving = false.obs;
  final error = ''.obs;

  // ── Tab Management ──
  final RxList<DashboardTab> openTabs = <DashboardTab>[].obs;
  final RxInt activeTabIndex = 0.obs;

  void openTab(DashboardTab newTab) {
    final existingIndex = openTabs.indexWhere((t) => t.id == newTab.id);
    if (existingIndex != -1) {
      activeTabIndex.value = existingIndex;
    } else {
      openTabs.add(newTab);
      activeTabIndex.value = openTabs.length - 1;
    }
  }

  void closeTab(String id) {
    final index = openTabs.indexWhere((t) => t.id == id);
    if (index != -1) {
      openTabs.removeAt(index);
      if (openTabs.isEmpty) {
        activeTabIndex.value = 0;
      } else if (activeTabIndex.value >= index) {
        if (activeTabIndex.value >= openTabs.length) {
          activeTabIndex.value = openTabs.length - 1;
        } else if (activeTabIndex.value == index) {
          activeTabIndex.value = index > 0 ? index - 1 : 0;
        } else {
          activeTabIndex.value--;
        }
      }
    }
  }

  @override
  void onInit() {
    super.onInit();
    fetchMyCompany();
  }

  Future<void> fetchMyCompany() async {
    isFetching.value = true;
    error.value = '';
    final result = await getMyCompanyUseCase(NoParams());
    result.fold(
      (failure) {
        final msg = failure.message.toLowerCase();
        // Silent cases:
        // - 404 / "not found": no company set up yet (normal for new tenants)
        // - AuthFailure.unauthorized (403): platform user has no company context
        final isSilent = msg.contains('404') ||
            msg.contains('not found') ||
            (failure is AuthFailure &&
                failure.reason == AuthFailureReason.unauthorized);
        if (isSilent) {
          error.value = '';
        } else {
          error.value = failure.message;
        }
        myCompany.value = null;
      },
      (company) {
        myCompany.value = company;
        error.value = '';
      },
    );
    isFetching.value = false;
  }

  Future<bool> saveCompany(Company company) async {
    isSaving.value = true;
    error.value = '';
    
    final isNew = myCompany.value == null || myCompany.value!.id == 0;
    
    final result = isNew 
      ? await createCompanyUseCase(company)
      : await updateCompanyUseCase(company);
      
    isSaving.value = false;
    
    return result.fold(
      (failure) {
        error.value = failure.message;
        ErrorHandler.show(failure);
        return false;
      },
      (successOrUnit) {
        Get.back();
        Get.snackbar('Success', isNew ? 'Company created successfully' : 'Company updated successfully');
        fetchMyCompany();
        return true;
      },
    );
  }
}
