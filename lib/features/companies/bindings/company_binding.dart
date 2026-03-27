import 'package:get/get.dart';
import '../../branches/bindings/branches_binding.dart';
import '../data/datasources/companies_remote_data_source.dart';
import '../data/repositories/companies_repository_impl.dart';
import '../domain/repositories/companies_repository.dart';
import '../domain/usecases/company_usecases.dart';
import '../presentation/controllers/company_controller.dart';

class CompanyBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<CompanyRemoteDataSource>(() => CompanyRemoteDataSourceImpl(apiService: Get.find(), apiHandler: Get.find()));
    Get.lazyPut<ICompanyRepository>(() => CompanyRepositoryImpl(remoteDataSource: Get.find()));
    
    Get.lazyPut(() => GetMyCompanyUseCase(Get.find()));
    Get.lazyPut(() => CreateCompanyUseCase(Get.find()));
    Get.lazyPut(() => UpdateCompanyUseCase(Get.find()));
    
    Get.lazyPut(() => CompanyController(
      getMyCompanyUseCase: Get.find(),
      createCompanyUseCase: Get.find(),
      updateCompanyUseCase: Get.find(),
    ));

    // Register branches dependencies for the dashboard tab
    Get.putAsync<void>(() async {
       BranchesBinding().dependencies();
    });
  }
}
