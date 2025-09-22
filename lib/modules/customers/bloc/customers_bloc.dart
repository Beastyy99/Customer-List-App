
import 'package:customer_app/model/customer_model.dart';
import 'package:customer_app/network/api_error/api_error.dart';
import 'package:customer_app/network/network_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'customers_repository.dart';



class CustomersState {
  final List<Users> customers;
  final bool isLoading;
  final bool hasMore;
  final String? customersErrorMessage;
  final String? searchErrorMessage;
  final List<Users> searchResults;
  final bool isSearching;
  final bool isSearchLoading;
  final int total;

  const CustomersState({
    this.customers = const [],
    this.isLoading = false,
    this.hasMore = true,
    this.customersErrorMessage,
    this.searchErrorMessage,
    this.searchResults = const [],
    this.isSearching = false,
    this.isSearchLoading = false,
    this.total = 0
  });

  CustomersState copyWith({
    List<Users>? customers,
    int? total,
    bool? isLoading,
    bool? hasMore,
    String? customersErrorMessage,
    String? searchErrorMessage,
    List<Users>? searchResults,
    bool? isSearching,
    bool? isSearchLoading,
  }) {
    return CustomersState(
      customers: customers ?? this.customers,
      isLoading: isLoading ?? this.isLoading,
      hasMore: hasMore ?? this.hasMore,
      customersErrorMessage: customersErrorMessage ?? this.customersErrorMessage,
      searchErrorMessage: searchErrorMessage ?? this.searchErrorMessage,
      searchResults: searchResults ?? this.searchResults,
      isSearching: isSearching ?? this.isSearching,
      isSearchLoading: isSearchLoading ?? this.isSearchLoading,
      total: total ?? this.total,
    );
  }
}

class CustomersNotifier extends StateNotifier<CustomersState> {
  final CustomersRepository _repository;
  CustomersNotifier(this._repository) : super(const CustomersState());
  int offset = 0;


  Future<void> fetchCustomers() async {
    if (state.isLoading || !state.hasMore) return;

    state = state.copyWith(isLoading: true);

    try {
      final response = await _repository.fetchCustomers(offset);
      final fetchedBatch = response.users ?? [];
      offset += 10;

      state = state.copyWith(
        customers: [...state.customers, ...fetchedBatch],
        hasMore: fetchedBatch.isNotEmpty,
        isLoading: false,
        total: response.total
      );
    } catch (e) {

      state = state.copyWith(
        isLoading: false,
        customersErrorMessage: setErrorMessage(e),
      );
    }
  }


  Future<void> searchCustomers(String query) async {
    if (query.isEmpty) {
      state = state.copyWith(isSearching: false, searchResults: []);
      return;
    }
    state = state.copyWith(isSearching: true, isSearchLoading: true);

    try {
      print(state.isSearchLoading);
      final results = await _repository.searchCustomers(query);
      state = state.copyWith(
        searchResults: results.users,
        isSearchLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isSearchLoading: false,searchErrorMessage: setErrorMessage(e));
    }
  }
  String setErrorMessage(e) {
    if (e is ApiError) {
      return e.apiErrorResponse?.message ??
          "Oops an error occurred, please try again later.";
    } else {
      return e.toString();
    }
  }
}
final customerProvider =
StateNotifierProvider<CustomersNotifier, CustomersState>((ref) {
  return CustomersNotifier(CustomersRepository(NetworkProvider()));
});


