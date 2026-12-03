import 'package:flutter_bloc/flutter_bloc.dart';

import 'splash_event.dart';
import 'splash_state.dart';

class SplashBloc extends Bloc<SplashEvent, SplashState> {
  SplashBloc() : super(SplashInit()) {
    on<NavigateToApp>((event, emit) async {
      await Future.delayed(Duration(milliseconds: 2200));
      emit(SplashCompleted());
    });
  }
}
