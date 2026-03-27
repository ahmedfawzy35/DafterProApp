import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/branch.dart';

abstract class IBranchRepository {
  Future<Either<Failure, List<Branch>>> getBranches();
  Future<Either<Failure, Branch>> getBranchById(int id);
  Future<Either<Failure, Branch>> createBranch(Branch branch);
  Future<Either<Failure, Unit>> updateBranch(Branch branch);
  Future<Either<Failure, Unit>> deleteBranch(int id);
  Future<Either<Failure, Map<String, dynamic>>> getBranchStatus(int id);
}
