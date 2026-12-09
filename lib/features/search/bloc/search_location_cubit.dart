import 'package:flutter_bloc/flutter_bloc.dart';

import '../../location/model/user_location.dart';

/// The place picked inside the search screen, or null = use the current
/// location (the app-wide LocationBloc). Lives only as long as the screen: it
/// is never saved, so the next visit starts from the current location again
/// and the home screen is not affected.
class SearchLocationCubit extends Cubit<UserLocation?> {
  SearchLocationCubit() : super(null);

  void select(UserLocation place) => emit(place);

  void useCurrent() => emit(null);
}
