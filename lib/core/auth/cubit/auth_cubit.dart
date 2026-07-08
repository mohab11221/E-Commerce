import 'package:dartz/dartz.dart';
import 'package:ecommerce_app/core/auth/cubit/auth_state.dart';
import 'package:ecommerce_app/core/auth/models/login_response_model.dart';
import 'package:ecommerce_app/core/auth/repo/auth_repo.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AuthCubit extends Cubit<AuthState> {
  final AuthRepo _authRepo;
  AuthCubit(this._authRepo) : super(AuthIntitial());
  void login({required username, required password}) async {
    emit(LoadingAuthState());
    final Either<String, LoginResponseModel> res = await _authRepo.login(
      username,
      password,
    );
    res.fold(
      (error) {
        emit(ErrorAuthState(error));
      },
      (right) {
        emit(SuccessAuthState("Login Successfully"));
      },
    );
  }
}
