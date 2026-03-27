import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/branch_repository.dart';

class GetBranchStatusUseCase implements UseCase<Map<String, dynamic>, int> {
  final IBranchRepository repository;

  GetBranchStatusUseCase(this.repository);

  @override
  Future<Either<Failure, Map<String, dynamic>>> call(int id) async {
    return await repository.getBranchStatus(id);
  }
}
