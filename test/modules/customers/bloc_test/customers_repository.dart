


import 'package:customer_app/model/customer_model.dart';
import 'package:customer_app/modules/customers/bloc/customers_repository.dart';

/// This shows success state
class FakeRepository implements CustomersRepository {
  @override
  Future<CustomerListResponse> fetchCustomers(int offset) async {

    await Future.delayed(const Duration(milliseconds: 100));
    return CustomerListResponse(
      users: List.generate(3, (i) => Users(firstName: "User $i",lastName: "Users $i",email:  "user$i@mail.com")),
      total: 30,
    );
  }

  @override
  Future<CustomerListResponse> searchCustomers(String query) async {
    await Future.delayed(const Duration(milliseconds: 100));
    return CustomerListResponse(
      users: List.generate(2, (i) => Users(firstName: "$query $i",lastName: query, email: "$query$i@mail.com")),
      total: 30,
    );
  }
}

/// This shows error state
class FakeErrorRepository implements CustomersRepository {
  @override
  Future<CustomerListResponse> fetchCustomers(int offset) async {
    throw Exception("Failed to fetch customers");
  }

  @override
  Future<CustomerListResponse> searchCustomers(String query) async {
    throw Exception("Search failed");
  }
}

/// This shows loading state
class FakeLoadingRepository implements CustomersRepository {
  final Duration delay;
  FakeLoadingRepository({this.delay = const Duration(milliseconds: 500)});

  @override
  Future<CustomerListResponse> fetchCustomers(int offset) async {
    await Future.delayed(delay);
    return CustomerListResponse(users: [Users(firstName: "Test",lastName: "User")], total: 1);
  }

  @override
  Future<CustomerListResponse> searchCustomers(String query) async {
    await Future.delayed(delay);
    return CustomerListResponse(users: [Users(firstName: "John",lastName: "Doe")], total: 1);
  }
}

