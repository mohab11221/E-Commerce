import 'package:ecommerce_app/core/auth/cubit/auth_cubit.dart';
import 'package:ecommerce_app/core/auth/repo/auth_repo.dart';
import 'package:ecommerce_app/core/networking/dio_helper.dart';
import 'package:ecommerce_app/core/utils/storage_helper.dart';
import 'package:ecommerce_app/features/cart_screen/cubit/cart_cubit.dart';
import 'package:ecommerce_app/features/cart_screen/repo/cart_repo.dart';
import 'package:ecommerce_app/features/home_screen/cubit/home_cubit.dart';
import 'package:ecommerce_app/features/home_screen/repo/home_repo.dart';
import 'package:ecommerce_app/features/product_screen/cubit/product_cubit.dart';
import 'package:ecommerce_app/features/product_screen/repo/product_repo.dart';
import 'package:get_it/get_it.dart';

GetIt sl = GetIt.instance;
void setupServiceLocator() {
  DioHelper dio = DioHelper();
  sl.registerSingleton<DioHelper>(dio);
  sl.registerLazySingleton(() => StorageHelper());
  sl.registerLazySingleton(() => AuthRepo(sl()));
  sl.registerLazySingleton(() => HomeRepo(sl()));
  sl.registerLazySingleton(() => ProductRepo(sl()));
  sl.registerLazySingleton(() => CartRepo(sl()));
  sl.registerFactory(() => AuthCubit(sl()));
  sl.registerFactory(() => HomeCubit(sl()));
  sl.registerFactory(() => ProductCubit(sl()));
  // CartCubit is a singleton so it's shared across screens
  sl.registerSingleton<CartCubit>(CartCubit(CartRepo(dio)));
}
