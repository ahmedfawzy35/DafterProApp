import 'package:get/get.dart';
import '../presentation/controllers/system_dashboard_controller.dart';
import '../presentation/controllers/system_companies_controller.dart';
import '../presentation/controllers/company_operations_controller.dart';
import '../../companies/data/datasources/companies_remote_data_source.dart';
import '../../companies/data/repositories/companies_repository_impl.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/network/api_handler.dart';

class SystemDashboardBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => SystemDashboardController());
    Get.lazyPut(() => SystemCompaniesController(
          repository: CompanyRepositoryImpl(
            remoteDataSource: CompanyRemoteDataSourceImpl(
              dioClient: Get.find<DioClient>(),
              apiHandler: Get.find<ApiHandler>(),
            ),
          ),
        ));
    Get.lazyPut(() => CompanyOperationsController(), fenix: true);
  }
}
