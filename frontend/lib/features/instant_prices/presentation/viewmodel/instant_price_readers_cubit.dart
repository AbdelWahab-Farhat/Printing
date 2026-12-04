import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/features/instant_prices/models/instant_prices.dart';
import 'package:dayaa/features/instant_prices/usecases/get_instant_price_readers.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'instant_price_readers_cubit.freezed.dart';

/// «الاطلاع على الأسعار» on the product page — who has read the latest instant-sale price change
/// (INSTANT-PRICES-HANDOVER.md §4.9; owner's decision 5, a placeholder until a real design).
class InstantPriceReadersCubit extends Cubit<InstantPriceReadersState> {
  InstantPriceReadersCubit({required GetInstantPriceReaders getReaders, required this.productId})
    : _getReaders = getReaders,
      super(const InstantPriceReadersState.loading());

  final GetInstantPriceReaders _getReaders;
  final int productId;

  Future<void> load() async {
    emit(const InstantPriceReadersState.loading());

    final result = await _getReaders(productId);
    if (isClosed) return;

    emit(
      result.fold(
        (failure) => InstantPriceReadersState.failure(failure),
        (readership) => InstantPriceReadersState.loaded(readership),
      ),
    );
  }
}

@freezed
sealed class InstantPriceReadersState with _$InstantPriceReadersState {
  const factory InstantPriceReadersState.loading() = InstantPriceReadersLoading;

  const factory InstantPriceReadersState.loaded(InstantPriceReadership readership) =
      InstantPriceReadersLoaded;

  const factory InstantPriceReadersState.failure(Failure failure) = InstantPriceReadersFailure;
}
