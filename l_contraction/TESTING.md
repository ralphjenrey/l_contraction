# Testing Guide for L Contraction Timer

This document provides instructions on how to run the automated tests for the Contraction Timer app.

## Test Structure

The app includes three types of tests:

### 1. Unit Tests (`test/labor_pattern_test.dart`)
Tests the 5-1-1 labor pattern analysis logic in isolation.

**What it tests:**
- Detection when all 5-1-1 criteria are met
- Rejection when criteria are not met
- Edge cases (exact boundaries, duration limits)
- Handling of incomplete contractions
- Time-based filtering (last hour only)

### 2. Widget Tests (`test/widget_test.dart`)
Tests individual widgets and UI components.

**What it tests:**
- Timer screen displays correctly
- Start/Stop button functionality
- Labor ready screen appearance when 5-1-1 rule is met
- Labor ready screen does not appear when criteria not met
- Date navigation (previous/next day buttons)
- All guidelines are displayed on labor ready screen
- Close button functionality

### 3. Integration Tests (`integration_test/app_test.dart`)
Tests the complete app flow end-to-end.

**What it tests:**
- Starting and stopping contractions
- Navigation between Timer and Analysis tabs
- Settings screen functionality
- Multiple contraction tracking
- State persistence across navigation
- Reset confirmation dialog

## Running the Tests

### Run All Unit and Widget Tests
```bash
flutter test
```

### Run Specific Test File
```bash
# Unit tests for 5-1-1 pattern logic
flutter test test/labor_pattern_test.dart

# Widget tests
flutter test test/widget_test.dart
```

### Run Integration Tests
Integration tests require a device or emulator to be running.

```bash
# On a connected device or emulator
flutter test integration_test/app_test.dart

# With verbose output
flutter test integration_test/app_test.dart -v
```

### Run Tests with Coverage
```bash
flutter test --coverage

# View coverage report (requires lcov)
genhtml coverage/lcov.info -o coverage/html
open coverage/html/index.html
```

## Test Results

All tests should pass and verify:

✅ **5-1-1 Rule Detection**
- Automatically shows labor ready screen when criteria met
- Does not show when criteria not met
- Correctly analyzes contractions from last hour only

✅ **UI Components**
- All screens render correctly
- Navigation works smoothly
- Buttons and interactions work as expected

✅ **BlocListener Functionality**
- Automatically triggers labor ready screen
- Prevents duplicate overlays
- Resets properly when closed

✅ **Date Navigation**
- Previous day button works
- Next day button disabled on today
- Date display updates correctly

## Continuous Integration

To set up CI/CD testing:

### GitHub Actions
Create `.github/workflows/test.yml`:

```yaml
name: Flutter Tests

on: [push, pull_request]

jobs:
  test:
    runs-on: ubuntu-latest
    
    steps:
    - uses: actions/checkout@v2
    - uses: subosito/flutter-action@v2
      with:
        flutter-version: '3.5.3'
    - run: flutter pub get
    - run: flutter test --coverage
    - uses: codecov/codecov-action@v2
      with:
        files: ./coverage/lcov.info
```

## Debugging Tests

### View Test Output
```bash
flutter test -v
```

### Run Single Test
```bash
flutter test test/widget_test.dart --name "Labor ready screen shows when 5-1-1 rule is met"
```

### Debug in IDE
- In VS Code: Click "Run Test" or "Debug Test" above test functions
- In Android Studio: Right-click test and select "Run" or "Debug"

## Test Coverage Goals

Target coverage:
- **Unit Tests**: 90%+ for business logic
- **Widget Tests**: 80%+ for UI components
- **Integration Tests**: All critical user flows

## Writing New Tests

### Adding a Unit Test
```dart
test('Description of what is being tested', () {
  // Arrange: Set up test data
  final contractions = createMockData();
  
  // Act: Execute the function
  final result = analyzeLaborPattern(contractions);
  
  // Assert: Verify the result
  expect(result['isReady'], true);
});
```

### Adding a Widget Test
```dart
testWidgets('Widget description', (WidgetTester tester) async {
  // Build the widget
  await tester.pumpWidget(MyWidget());
  
  // Interact with the widget
  await tester.tap(find.text('Button'));
  await tester.pumpAndSettle();
  
  // Verify the result
  expect(find.text('Result'), findsOneWidget);
});
```

### Adding an Integration Test
```dart
testWidgets('End-to-end flow description', (WidgetTester tester) async {
  // Start the app
  app.main();
  await tester.pumpAndSettle();
  
  // Perform user actions
  await tester.tap(find.text('Start'));
  await tester.pump(Duration(seconds: 2));
  
  // Verify outcome
  expect(find.text('Stop'), findsOneWidget);
});
```

## Common Issues

### Tests Fail Due to Missing Dependencies
```bash
flutter pub get
```

### Integration Tests Don't Run
- Ensure a device or emulator is running
- Check that the device is visible: `flutter devices`

### Timeout Issues
Increase timeout for slow tests:
```dart
testWidgets('Test', (tester) async {
  // ...
}, timeout: Timeout(Duration(minutes: 2)));
```

## Mock Data

Helper functions are provided to create test data:
- `createMockContractions511Met()` - Creates contractions that meet 5-1-1 rule
- `createMockContractionsNotMet()` - Creates contractions that don't meet criteria
- `createContractions()` - Flexible helper with customizable parameters

## Next Steps

1. Run all tests to ensure everything passes
2. Add more test cases as new features are developed
3. Set up CI/CD pipeline for automatic testing
4. Monitor test coverage and maintain above 80%

## Resources

- [Flutter Testing Documentation](https://docs.flutter.dev/testing)
- [Widget Testing Guide](https://docs.flutter.dev/cookbook/testing/widget)
- [Integration Testing Guide](https://docs.flutter.dev/testing/integration-tests)

