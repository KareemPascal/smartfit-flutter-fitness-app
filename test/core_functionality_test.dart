import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:smartfit/viewmodels/user_viewmodel.dart';
import 'package:smartfit/models/user.dart';
import 'helpers/mocks.mocks.dart';

void main() {
  late MockFirebaseAuth mockAuth;
  late MockFirebaseFirestore mockFirestore;
  late MockDriveService mockDriveService;
  late MockFirestoreService mockFirestoreService;
  late UserViewModel viewModel;

  setUp(() {
    mockAuth = MockFirebaseAuth();
    mockFirestore = MockFirebaseFirestore();
    mockDriveService = MockDriveService();
    mockFirestoreService = MockFirestoreService();

    when(mockAuth.currentUser).thenReturn(null);
    when(mockAuth.authStateChanges()).thenAnswer((_) => const Stream.empty());

    viewModel = UserViewModel(
      authInstance: mockAuth,
      firestoreInstance: mockFirestore,
      driveService: mockDriveService,
      firestoreService: mockFirestoreService,
    );
  });

  group('Core Functionality Unit Tests', () {
    // 1. Data Retrieval Test
    test(
      'Data Retrieval - loadUserProfile correctly fetches and populates user data',
      () async {
        final uid = 'test-uid-123';
        final testUser = User(
          email: 'test@example.com',
          name: 'Unit Tester',
          age: 30,
          weight: 75.0,
        );

        // Setup Mock: Firestore should NOT be called directly for user data if ViewModel uses FirestoreService optimally,
        // but current implementation might checking usage.
        // Based on revert, UserViewModel calls _firestore.collection... directly in loadUserProfile

        final mockCollection = MockCollectionReference<Map<String, dynamic>>();
        final mockDoc = MockDocumentReference<Map<String, dynamic>>();
        final mockSnapshot = MockDocumentSnapshot<Map<String, dynamic>>();

        when(mockFirestore.collection('users')).thenReturn(mockCollection);
        when(mockCollection.doc(uid)).thenReturn(mockDoc);
        when(mockDoc.get()).thenAnswer((_) async => mockSnapshot);

        when(mockSnapshot.exists).thenReturn(true);
        when(mockSnapshot.data()).thenReturn(testUser.toJson());

        // The profile is loaded for the account that is signed in.
        final signedIn = MockUser();
        when(signedIn.uid).thenReturn(uid);
        when(signedIn.email).thenReturn('test@example.com');
        when(signedIn.displayName).thenReturn(null);
        when(mockAuth.currentUser).thenReturn(signedIn);

        // Stubs for other calls
        when(
          mockFirestoreService.getPersonalRecords(uid),
        ).thenAnswer((_) async => {});
        when(mockFirestoreService.getHistory(uid)).thenAnswer((_) async => []);

        // Execute
        await viewModel.loadUserProfile(uid);

        // Verify
        expect(viewModel.user.name, 'Unit Tester');
        expect(viewModel.user.age, 30);
        expect(viewModel.user.email, 'test@example.com');
      },
    );

    // 2. Form Validation Test
    test(
      'Form Validation - isProfileComplete returns correct validation status',
      () {
        // Case A: Incomplete Profile
        viewModel.updateName('');
        expect(viewModel.isProfileComplete, false, reason: 'Name is empty');

        viewModel.updateName('Valid Name');
        expect(
          viewModel.isProfileComplete,
          false,
          reason: 'Age/Weight/Height missing',
        );

        // Case B: Complete Profile
        viewModel.updateAge('25');
        viewModel.updateWeight('70');
        viewModel.updateHeight('175');
        expect(
          viewModel.isProfileComplete,
          false,
          reason: 'Health data needs explicit consent',
        );

        viewModel.setConsent(true);
        expect(
          viewModel.isProfileComplete,
          true,
          reason: 'All fields provided and consent given',
        );
      },
    );

    // 3. Event Handling Test
    test(
      'Event Handling - incrementPersonalRecords updates state and persists data',
      () async {
        final uid = 'test-uid-event';
        // Setup Initial State directly in PR map
        // Accessing private _personalRecords is not possible directly, but we can assume empty initially

        // Mock Auth for saving
        final mockUser = MockUser();
        when(mockAuth.currentUser).thenReturn(mockUser);
        when(mockUser.uid).thenReturn(uid);

        when(
          mockFirestoreService.savePersonalRecords(any, any),
        ).thenAnswer((_) async {});

        // Event: Increment Bench Press
        await viewModel.incrementPersonalRecords(['Bench Press']);

        // Verify State Update
        expect(
          viewModel.personalRecords['Bench Press'],
          5.0,
          reason: 'Started at 0, +5',
        );

        // Event: Increment Again
        await viewModel.incrementPersonalRecords(['Bench Press']);
        expect(
          viewModel.personalRecords['Bench Press'],
          10.0,
          reason: '5 + 5 = 10',
        );

        // Verify Persistence Call
        // Logic Note: Map reference is mutable, so earlier calls might appear to have new values in Mockito logic depending on capture.
        // Safest is to just verify it was called twice in total (once for each increment).
        verify(mockFirestoreService.savePersonalRecords(any, any)).called(2);
      },
    );
  });
}
