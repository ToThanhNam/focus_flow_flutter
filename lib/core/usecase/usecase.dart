import 'package:dartz/dartz.dart';
import 'package:focus_flow_flutter/core/errors/failures.dart';

abstract interface class UseCase<SuccessType, Params> {
  Future<Either<Failure, SuccessType>> call(Params params);
}

class NoParams {}
