import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/graphql/graphql_exceptions.dart';
import '../../../domain/repositories/auth_repository.dart';
import 'auth_event.dart' as events;
import 'auth_state.dart' as states;

class AuthBloc extends Bloc<events.AuthEvent, states.AuthState> {
  AuthBloc({required AuthRepository authRepository})
      : _authRepository = authRepository,
        super(const states.AuthInitial()) {
    on<events.AuthBootstrapRequested>(_onBootstrapRequested);
    on<events.OtpRequested>(_onOtpRequested);
    on<events.LoginRequested>(_onLoginRequested);
    on<events.LogoutRequested>(_onLogoutRequested);
  }

  final AuthRepository _authRepository;

  Future<void> _onBootstrapRequested(
    events.AuthBootstrapRequested event,
    Emitter<states.AuthState> emit,
  ) async {
    emit(const states.AuthLoading());
    final token = await _authRepository.getValidUserToken();
    if (token != null) {
      emit(const states.Authenticated());
    } else {
      emit(const states.Unauthenticated());
    }
  }

  Future<void> _onOtpRequested(
    events.OtpRequested event,
    Emitter<states.AuthState> emit,
  ) async {
    emit(const states.AuthLoading());
    try {
      await _authRepository.requestOtp(event.phone);
      emit(states.OtpRequested(phone: event.phone));
    } on GraphqlRequestException catch (e) {
      emit(states.AuthFailure(e.message));
    } on AuthRequiredException catch (e) {
      emit(states.AuthFailure(e.message));
    } catch (e) {
      emit(states.AuthFailure(e.toString()));
    }
  }

  Future<void> _onLoginRequested(
    events.LoginRequested event,
    Emitter<states.AuthState> emit,
  ) async {
    emit(const states.AuthLoading());
    try {
      await _authRepository.loginOrSignup(event.phone, event.pinCode);
      emit(const states.Authenticated());
    } on GraphqlRequestException catch (e) {
      emit(states.AuthFailure(e.message));
    } catch (e) {
      emit(states.AuthFailure(e.toString()));
    }
  }

  Future<void> _onLogoutRequested(
    events.LogoutRequested event,
    Emitter<states.AuthState> emit,
  ) async {
    await _authRepository.logout();
    emit(const states.Unauthenticated());
  }
}
