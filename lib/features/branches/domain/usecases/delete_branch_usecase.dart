import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/branch_repository.dart';

class DeleteBranchUseCase implements UseCase<Unit, int> {
  final IBranchRepository repository;

  DeleteBranchUseCase(this.repository);

  @override
  Future<Either<Failure, Unit>> call(int id) async {
    return await repository.deleteBranch(id);
  }
}
