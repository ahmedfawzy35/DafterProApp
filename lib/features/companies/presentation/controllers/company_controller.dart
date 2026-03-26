import 'package:get/get.dart';
import '../../domain/entities/company.dart';
import '../../domain/usecases/get_my_company_usecase.dart';
import '../../domain/usecases/create_company_usecase.dart';
import '../../domain/usecases/update_my_company_usecase.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../../core/utils/error_handler.dart';

class CompanyController extends GetxController {
  final GetMyCompanyUseCase getMyCompanyUseCase;
  final CreateCompanyUseCase createCompanyUseCase;
  final UpdateMyCompanyUseCase updateMyCompanyUseCase;

  CompanyController({
    required this.getMyCompanyUseCase,
    required this.createCompanyUseCase,
    required this.updateMyCompanyUseCase,
  });

  final Rx<Company?> myCompany = Rx<Company?>(null);
  final isFetching = false.obs;
  final isSaving = false.obs;
  final error = ''.obs;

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
        if (failure.message.contains('404') || failure.message.toLowerCase().contains('not found')) {
          error.value = ''; // 404 means no company setup yet, totally normal.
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
      : await updateMyCompanyUseCase(company);
      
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
