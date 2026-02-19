import 'package:equatable/equatable.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

class AuthBootstrapRequested extends AuthEvent {
  const AuthBootstrapRequested();
}

class OtpRequested extends AuthEvent {
  const OtpRequested(this.phone);
  final String phone;

  @override
  List<Object?> get props => [phone];
}

class LoginRequested extends AuthEvent {
  const LoginRequested(this.phone, this.pinCode);
  final String phone;
  final String pinCode;

  @override
  List<Object?> get props => [phone, pinCode];
}

class LogoutRequested extends AuthEvent {
  const LogoutRequested();
}
