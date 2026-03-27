import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/branch.dart';
import '../repositories/branch_repository.dart';

class GetBranchByIdUseCase implements UseCase<Branch, int> {
  final IBranchRepository repository;

  GetBranchByIdUseCase(this.repository);

  @override
  Future<Either<Failure, Branch>> call(int id) async {
    return await repository.getBranchById(id);
  }
}
