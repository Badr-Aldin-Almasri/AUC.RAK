abstract class AuthStates {}

class AuthInitialState extends AuthStates {}

class VerifyCodeLoadingState extends AuthStates {}

class ResetPasswordLoadingState extends AuthStates {}

class SendCodeLoadingState extends AuthStates {}

class SendCodeLoadedState extends AuthStates {}

class VerifyCodeLoadedState extends AuthStates {}

class ResetPasswordLoadedState extends AuthStates {}

class SendCodeErrorState extends AuthStates {
  final String error;

  SendCodeErrorState(this.error);
}

class VerifyCodeErrorState extends AuthStates {
  final String error;

  VerifyCodeErrorState(this.error);
}

class ResetPasswordErrorState extends AuthStates {
  final String error;

  ResetPasswordErrorState(this.error);
}

class LoginLoadingState extends AuthStates {}

class LoginLoadedState extends AuthStates {}

class LoginErrorState extends AuthStates {
  final String error;

  LoginErrorState(this.error);
}

class RegisterLoadingState extends AuthStates {}

class RegisterLoadedState extends AuthStates {}

class RegisterErrorState extends AuthStates {
  final String error;

  RegisterErrorState(this.error);
}

class GetCountriesLoadingState extends AuthStates {}

class GetCountriesLoadedState extends AuthStates {}

class GetCountriesErrorState extends AuthStates {
  final String error;

  GetCountriesErrorState(this.error);
}

class CheckPhoneLoadingState extends AuthStates {}

class CheckPhoneLoadedState extends AuthStates {}

class CheckPhoneErrorState extends AuthStates {
  final String error;

  CheckPhoneErrorState(this.error);
}

class LogoutLoadingState extends AuthStates {}

class LogoutLoadedState extends AuthStates {}

class LogoutErrorState extends AuthStates {
  final String error;

  LogoutErrorState(this.error);
}

class DeleteAccLoadingState extends AuthStates {}

class DeleteAccLoadedState extends AuthStates {}

class DeleteAccErrorState extends AuthStates {
  final String error;

  DeleteAccErrorState(this.error);
}

class CheckOtpLoadingState extends AuthStates {}

class CheckOtpLoadedState extends AuthStates {}

class CheckOtpErrorState extends AuthStates {
  final String error;

  CheckOtpErrorState(this.error);
}

class CheckPhoneAndPasswordLoadingState extends AuthStates {}

class CheckPhoneAndPasswordLoadedState extends AuthStates {}

class CheckPhoneAndPasswordErrorState extends AuthStates {
  final String error;

  CheckPhoneAndPasswordErrorState(this.error);
}

class GetMobileOTPLoadingState extends AuthStates {}

class GetMobileOTPLoadedState extends AuthStates {
  final String otp;
  GetMobileOTPLoadedState(this.otp);
}

class GetMobileOTPErrorState extends AuthStates {
  final String error;

  GetMobileOTPErrorState(this.error);
}
