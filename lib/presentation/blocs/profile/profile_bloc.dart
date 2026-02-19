import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/graphql/graphql_exceptions.dart';
import '../../../domain/repositories/profile_repository.dart';
import 'profile_event.dart';
import 'profile_state.dart';

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  ProfileBloc({required ProfileRepository profileRepository})
      : _profileRepository = profileRepository,
        super(const ProfileInitial()) {
    on<ProfileRequested>(_onProfileRequested);
  }

  final ProfileRepository _profileRepository;

  Future<void> _onProfileRequested(
    ProfileRequested event,
    Emitter<ProfileState> emit,
  ) async {
    emit(const ProfileLoading());
    try {
      final profile = await _profileRepository.fetchProfile();
      emit(ProfileLoaded(profile));
    } on AuthRequiredException catch (e) {
      emit(ProfileFailure(e.message));
    } catch (e) {
      emit(ProfileFailure(e.toString()));
    }
  }
}
