import 'package:datafarm/services/data/bloc/data_event.dart';
import 'package:datafarm/services/data/bloc/data_state.dart';
import 'package:bloc/bloc.dart';

class DataBloc extends Bloc<DataEvent, DataState> {
  DataBloc() : super(const DataStateUninitialised()) {
    on<DataEventInitialise>((event, emit) async {});
  }
}
