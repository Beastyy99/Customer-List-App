import 'package:customer_app/modules/customers/bloc/customers_bloc.dart';
import 'package:customer_app/modules/customers/ui/customer_list_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
import 'bloc_test/customers_repository.dart';

void main() {
  group('CustomersNotifier', () {
    late ProviderContainer container;

    setUp(() {
      container = ProviderContainer(overrides: [
        customerProvider.overrideWith(
              (ref) => CustomersNotifier(FakeRepository()),
        ),
      ]);
    });

    test('initial state is loading=false and empty', () {
      final state = container.read(customerProvider);
      expect(state.isLoading, false);
      expect(state.customers, isEmpty);
    });

    test('loading flag is true during fetch', () async {
      final future = container.read(customerProvider.notifier).fetchCustomers();

      final loadingState = container.read(customerProvider);
      expect(loadingState.isLoading, true);

      await future;

      final finalState = container.read(customerProvider);
      expect(finalState.isLoading, false);
    });

    test('fetchCustomers adds customers to the state', () async {
      await container.read(customerProvider.notifier).fetchCustomers();
      final state = container.read(customerProvider);
      expect(state.customers.length, greaterThan(0));
      expect(state.customersErrorMessage, isNull);
    });

    test('searchCustomers replaces list with search results', () async {
      await container.read(customerProvider.notifier).searchCustomers('John');
      final state = container.read(customerProvider);
      expect(
        state.customers.every((c) => c.firstName?.contains('John') ?? false),
        true,
      );
    });

    test('error during fetch sets errorMessage', () async {
      final errorContainer = ProviderContainer(overrides: [
        customerProvider.overrideWith(
              (ref) => CustomersNotifier(FakeErrorRepository()),
        ),
      ]);

      await errorContainer.read(customerProvider.notifier).fetchCustomers();
      final state = errorContainer.read(customerProvider);

      expect(state.customersErrorMessage, isNotNull);
      expect(state.customers, isEmpty);
    });
  });

  group('CustomerListScreen UI', () {
    testWidgets('displays customers after loading', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            customerProvider.overrideWith(
                  (ref) => CustomersNotifier(FakeRepository()),
            ),
          ],
          child: const MaterialApp(home: CustomerListScreen()),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('User 0 Users 0'), findsOneWidget);
      expect(find.text('User 1 Users 1'), findsOneWidget);
      expect(find.text('User 2 Users 2'), findsOneWidget);

    });

    testWidgets('shows error when fetch fails', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            customerProvider.overrideWith(
                  (ref) => CustomersNotifier(FakeErrorRepository()),
            ),
          ],
          child: const MaterialApp(home: CustomerListScreen()),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.textContaining('Failed'), findsOneWidget);
    });

    testWidgets('search displays search results', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            customerProvider.overrideWith(
                  (ref) => CustomersNotifier(FakeRepository()),
            ),
          ],
          child: const MaterialApp(home: CustomerListScreen()),
        ),
      );

      await tester.enterText(find.byType(TextField), 'John');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();

      expect(find.text('John0@mail.com'), findsOneWidget);
      expect(find.text('John1@mail.com'), findsOneWidget);
      expect(find.text('John 1 John'), findsOneWidget);
    });

    testWidgets('shows loading indicator while fetching', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            customerProvider.overrideWith(
                  (ref) => CustomersNotifier(FakeLoadingRepository(
                    delay: const Duration(milliseconds: 500)
                  )),
            ),
          ],
          child: const MaterialApp(home: CustomerListScreen()),
        ),
      );

      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();

      // list should show after loading done
      expect(find.byType(ListView), findsOneWidget);
    });
  });
}
