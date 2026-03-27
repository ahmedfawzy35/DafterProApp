import 'package:get/get.dart';
import '../../../../core/network/api_handler.dart';
import '../../../../core/network/api_service.dart';
import '../data/datasources/branch_remote_datasource.dart';
import '../data/repositories/branch_repository_impl.dart';
import '../domain/repositories/branch_repository.dart';
import '../domain/usecases/get_branches_usecase.dart';
import '../domain/usecases/get_branch_by_id_usecase.dart';
import '../domain/usecases/create_branch_usecase.dart';
import '../domain/usecases/update_branch_usecase.dart';
import '../domain/usecases/delete_branch_usecase.dart';
import '../presentation/controllers/branches_controller.dart';

class BranchesBinding extends Bindings {
  @override
  void dependencies() {
    // Datasource
    Get.lazyPut<BranchRemoteDataSource>(
      () => BranchRemoteDataSourceImpl(
        apiService: Get.find<ApiService>(),
        apiHandler: Get.find<ApiHandler>(),
      ),
    );

    // Repository
    Get.lazyPut<IBranchRepository>(
      () => BranchRepositoryImpl(remoteDataSource: Get.find<BranchRemoteDataSource>()),
    );

    // Usecases
    Get.lazyPut(() => GetBranchesUseCase(Get.find<IBranchRepository>()));
    Get.lazyPut(() => GetBranchByIdUseCase(Get.find<IBranchRepository>()));
    Get.lazyPut(() => CreateBranchUseCase(Get.find<IBranchRepository>()));
    Get.lazyPut(() => UpdateBranchUseCase(Get.find<IBranchRepository>()));
    Get.lazyPut(() => DeleteBranchUseCase(Get.find<IBranchRepository>()));

    // Controller
    Get.lazyPut<BranchesController>(
      () => BranchesController(
        getBranches: Get.find<GetBranchesUseCase>(),
        getBranchById: Get.find<GetBranchByIdUseCase>(),
        createBranch: Get.find<CreateBranchUseCase>(),
        updateBranch: Get.find<UpdateBranchUseCase>(),
        deleteBranch: Get.find<DeleteBranchUseCase>(),
      ),
    );
  }
}
