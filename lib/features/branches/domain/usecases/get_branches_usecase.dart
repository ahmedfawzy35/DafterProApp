import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/branch.dart';
import '../repositories/branch_repository.dart';

class GetBranchesUseCase implements UseCase<List<Branch>, NoParams> {
  final IBranchRepository repository;

  GetBranchesUseCase(this.repository);

  @override
  Future<Either<Failure, List<Branch>>> call(NoParams params) async {
    return await repository.getBranches();
  }
}
