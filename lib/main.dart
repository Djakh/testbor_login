import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:graphql_flutter/graphql_flutter.dart';

import 'core/graphql/graphql_client_factory.dart';
import 'core/storage/secure_storage_service.dart';
import 'data/datasources/auth_remote_data_source.dart';
import 'data/datasources/profile_remote_data_source.dart';
import 'data/repositories/auth_repository_impl.dart';
import 'data/repositories/profile_repository_impl.dart';
import 'domain/repositories/auth_repository.dart';
import 'domain/repositories/profile_repository.dart';
import 'presentation/blocs/auth/auth_bloc.dart';
import 'presentation/blocs/auth/auth_event.dart' as auth_event;
import 'presentation/blocs/auth/auth_state.dart' as auth_state;
import 'presentation/blocs/profile/profile_bloc.dart';
import 'presentation/pages/home_page.dart';
import 'presentation/pages/otp_page.dart';
import 'presentation/pages/phone_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initHiveForFlutter();

  final storage = SecureStorageService();
  final clientFactory = GraphQLClientFactory(
    authEndpoint: 'https://api.testbor.com/auth/graphql',
    profileEndpoint: 'https://api.testbor.com/profile/graphql',
  );

  final authRepository = AuthRepositoryImpl(
    remoteDataSource: AuthRemoteDataSource(
      client: clientFactory.createAuthClient(),
    ),
    storage: storage,
  );

  final profileRepository = ProfileRepositoryImpl(
    remoteDataSource: ProfileRemoteDataSource(
      client: clientFactory.createProfileClient(),
    ),
    storage: storage,
  );

  runApp(MyApp(
    authRepository: authRepository,
    profileRepository: profileRepository,
  ));
}

class MyApp extends StatelessWidget {
  const MyApp({
    super.key,
    required this.authRepository,
    required this.profileRepository,
  });

  final AuthRepository authRepository;
  final ProfileRepository profileRepository;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>(
          create: (_) => AuthBloc(authRepository: authRepository)
            ..add(const auth_event.AuthBootstrapRequested()),
        ),
        BlocProvider<ProfileBloc>(
          create: (_) => ProfileBloc(profileRepository: profileRepository),
        ),
      ],
      child: MaterialApp(
        title: 'Testbor Login',
        theme: ThemeData(useMaterial3: true),
        home: const AuthGate(),
      ),
    );
  }
}

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  auth_state.AuthState? _lastStableState;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, auth_state.AuthState>(builder: (context, state) {
      if (state is auth_state.AuthInitial) {
        return const SplashPage();
      }

      if (state is auth_state.AuthFailure || state is auth_state.AuthLoading) {
        final fallback = _lastStableState ?? const auth_state.Unauthenticated();
        return _buildForState(fallback);
      }

      _lastStableState = state;
      return _buildForState(state);
    });
  }

  Widget _buildForState(auth_state.AuthState state) {
    if (state is auth_state.Authenticated) {
      return const HomePage();
    }
    if (state is auth_state.OtpRequested) {
      return OtpPage(phone: state.phone);
    }
    return const PhonePage();
  }
}

class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
}
