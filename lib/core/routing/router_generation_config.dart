import 'package:ecommerce_app/core/auth/cubit/auth_cubit.dart';
import 'package:ecommerce_app/core/auth/login_screen.dart';
import 'package:ecommerce_app/core/auth/register_screen.dart';
import 'package:ecommerce_app/core/routing/app_routes.dart';
import 'package:ecommerce_app/core/utils/service_locator.dart';
import 'package:ecommerce_app/features/address/address_screen.dart';
import 'package:ecommerce_app/features/cart_screen/cubit/cart_cubit.dart';
import 'package:ecommerce_app/features/home_screen/cubit/home_cubit.dart';
import 'package:ecommerce_app/features/main_screen/main_screen.dart';
import 'package:ecommerce_app/features/product_screen/cubit/product_cubit.dart';
import 'package:ecommerce_app/features/product_screen/product_screen.dart';
import 'package:ecommerce_app/features/my_details/my_details_screen.dart';
import 'package:ecommerce_app/features/my_orders/my_orders_screen.dart';
import 'package:ecommerce_app/features/faq/faq_screen.dart';
import 'package:ecommerce_app/features/help_center/help_center_screen.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class RouterGenerationConfig {
  static GoRouter goRouter = GoRouter(
    initialLocation: AppRoutes.loginScreen,
    routes: [
      GoRoute(
        name: AppRoutes.loginScreen,
        path: AppRoutes.loginScreen,
        builder: (context, state) => BlocProvider(
          create: (context) => sl<AuthCubit>(),
          child: const LoginScreen(),
        ),
      ),
      GoRoute(
        name: AppRoutes.registerScreen,
        path: AppRoutes.registerScreen,
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        name: AppRoutes.mainScreen,
        path: AppRoutes.mainScreen,
        builder: (context, state) => MultiBlocProvider(
          providers: [
            BlocProvider(
              create: (context) => sl<HomeCubit>()..loadHomeData(),
            ),
            BlocProvider.value(
              value: sl<CartCubit>(),
            ),
          ],
          child: const MainScreen(),
        ),
      ),
      GoRoute(
        name: AppRoutes.productScreen,
        path: "${AppRoutes.productScreen}/:productId",
        builder: (context, state) {
          final productId =
              int.parse(state.pathParameters['productId'] ?? '0');
          return MultiBlocProvider(
            providers: [
              BlocProvider(
                create: (context) =>
                    sl<ProductCubit>()..loadProduct(productId),
              ),
              BlocProvider.value(
                value: sl<CartCubit>(),
              ),
            ],
            child: const ProductScreen(),
          );
        },
      ),
      GoRoute(
        name: AppRoutes.addressScreen,
        path: AppRoutes.addressScreen,
        builder: (context, state) => const AddressScreen(),
      ),
      GoRoute(
        name: AppRoutes.myOrdersScreen,
        path: AppRoutes.myOrdersScreen,
        builder: (context, state) => const MyOrdersScreen(),
      ),
      GoRoute(
        name: AppRoutes.myDetailsScreen,
        path: AppRoutes.myDetailsScreen,
        builder: (context, state) => const MyDetailsScreen(),
      ),
      GoRoute(
        name: AppRoutes.faqScreen,
        path: AppRoutes.faqScreen,
        builder: (context, state) => const FaqScreen(),
      ),
      GoRoute(
        name: AppRoutes.helpCenterScreen,
        path: AppRoutes.helpCenterScreen,
        builder: (context, state) => const HelpCenterScreen(),
      ),
    ],
  );
}
