
import 'package:customer_app/model/customer_model.dart';
import 'package:customer_app/network/endpoints/customer_urls.dart';
import 'package:customer_app/network/network_interface.dart';
import 'package:dio/dio.dart';

class CustomersRepository {
  late final NetworkInterface _networkProvider;

  CustomersRepository(this._networkProvider);

  Future<CustomerListResponse> fetchCustomers(int offset) async {
    try {
      Response response = await _networkProvider.request(
          path: CustomerUrl.fetchUsers, method: RequestMethod.get, queryParams: {
        "limit": 10,
        "skip": offset
      });
      return CustomerListResponse.fromJson(response.data);
    } catch(e) {
      rethrow;
    }
  }

  Future<CustomerListResponse> searchCustomers(String query) async {
    try {
      Response response = await _networkProvider.request(
          path: CustomerUrl.searchUsers, method: RequestMethod.get, queryParams: {
        "q": query,
      });
      return CustomerListResponse.fromJson(response.data);
    } catch(e) {
      rethrow;
    }
  }
}