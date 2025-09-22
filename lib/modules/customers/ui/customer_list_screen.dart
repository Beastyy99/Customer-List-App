import 'dart:async';
import 'package:customer_app/modules/customers/bloc/customers_bloc.dart';
import 'package:customer_app/utility/debounce_search_box.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'ui_component.dart';

class CustomerListScreen extends ConsumerStatefulWidget {
  static const String routeName = "customer_list_screen";

  const CustomerListScreen({super.key});

  @override
  ConsumerState createState() => _CustomerListScreenState();
}

class _CustomerListScreenState extends ConsumerState<CustomerListScreen> {
  final _scrollController = ScrollController();
  late FocusNode textFieldFocusNode = FocusNode();

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      ref.read(customerProvider.notifier).offset = 0;
      ref.read(customerProvider.notifier).fetchCustomers();
    });
    _scrollController.addListener(_loadMore);
    super.initState();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    textFieldFocusNode.dispose();
    super.dispose();
  }

  Timer? _debounceTimer;

  void _loadMore() {
    if (_debounceTimer?.isActive ?? false) _debounceTimer!.cancel();

    _debounceTimer = Timer(const Duration(milliseconds: 100), () {
      final customerNotifier = ref.read(customerProvider.notifier);
      final state = ref.read(customerProvider);
      final preloadMargin = MediaQuery.of(context).size.height * 0.20;

      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - preloadMargin) {
        if (!state.isLoading && state.customers.length < state.total) {
          customerNotifier.fetchCustomers();
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    var state = ref.watch(customerProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        centerTitle: true,
        backgroundColor: const Color(0xff191919),
        leading: IconButton(
            onPressed: () {
              Navigator.pop(context);
            },
            icon: const Icon(Icons.arrow_back)),
        title: const Text(
          "Customers",
          style: TextStyle(
              fontWeight: FontWeight.w700, fontSize: 18, color: Colors.white),
        ),
      ),
      body: Column(
        children: [
          const SizedBox(
            height: 10,
          ),
          DebounceSearchBox(
            focusNode: textFieldFocusNode,
            onSearch: (query) {
              ref.read(customerProvider.notifier).searchCustomers(query);
            },
          ),
          Expanded(
            child: Builder(builder: (_) {
              if (state.isSearching) {
                if (state.isSearchLoading) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (state.searchErrorMessage != null) {
                  return Center(
                      child: Text(state.searchErrorMessage ??
                          'Unable to answer this request'));
                }
                if (state.searchResults.isEmpty) {
                  return const Center(child: Text("No customer found"));
                }
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: state.searchResults.length,
                  physics: const BouncingScrollPhysics(),
                  itemBuilder: (context, index) {
                    final user = state.searchResults[index];
                    return CustomerCard(
                      image: user.image ?? '',
                      fullName: "${user.firstName} ${user.lastName}",
                      email: user.email ?? '',
                    );
                  },
                );
              } else {
                if (state.isLoading && state.customers.isEmpty) {
                  return SizedBox(
                    width: double.infinity,
                    height: MediaQuery.of(context).size.height,
                    child: const Center(
                      child: CircularProgressIndicator(
                        color: Colors.purple,
                      ),
                    ),
                  );
                }
                if (state.customersErrorMessage != null) {
                  return Center(
                      child: Text(state.customersErrorMessage ??
                          'Unable to answer this request'));
                }

                return state.customers.isNotEmpty == true
                    ? Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: ListView.builder(
                          itemCount: state.customers.length + 1,
                          physics: const BouncingScrollPhysics(),
                          controller: _scrollController,
                          itemBuilder: (context, index) {
                            if (index < state.customers.length) {
                              final user = state.customers[index];
                              return CustomerCard(
                                image: user.image ?? '',
                                fullName: "${user.firstName} ${user.lastName}",
                                email: user.email ?? '',
                              );
                            } else {
                              if (state.isLoading &&
                                  state.customers.isNotEmpty) {
                                return const Padding(
                                  padding: EdgeInsets.all(16.0),
                                  child: Center(child: Text("Loading...")),
                                );
                              } else {
                                return const SizedBox.shrink();
                              }
                            }
                          },
                        ),
                      )
                    : SizedBox(
                        width: double.infinity,
                        height: MediaQuery.of(context).size.height,
                        child: const Center(
                          child: Text("No results found"),
                        ),
                      );
              }
            }),
          )
        ],
      ),
    );
  }
}
