import 'package:get/get.dart';
import '../data/datasources/companies_remote_data_source.dart';
import '../data/repositories/companies_repository_impl.dart';
import '../domain/repositories/companies_repository.dart';
import '../domain/usecases/create_company_usecase.dart';
import '../domain/usecases/get_my_company_usecase.dart';
import '../domain/usecases/update_my_company_usecase.dart';
import '../presentation/controllers/company_controller.dart';

class CompanyBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<CompanyRemoteDataSource>(() => CompanyRemoteDataSourceImpl(apiService: Get.find(), apiHandler: Get.find()));
    Get.lazyPut<ICompanyRepository>(() => CompanyRepositoryImpl(remoteDataSource: Get.find()));
    
    Get.lazyPut(() => GetMyCompanyUseCase(Get.find()));
    Get.lazyPut(() => CreateCompanyUseCase(Get.find()));
    Get.lazyPut(() => UpdateMyCompanyUseCase(Get.find()));
    
    Get.lazyPut(() => CompanyController(
      getMyCompanyUseCase: Get.find(),
      createCompanyUseCase: Get.find(),
      updateMyCompanyUseCase: Get.find(),
    ));
  }
}
