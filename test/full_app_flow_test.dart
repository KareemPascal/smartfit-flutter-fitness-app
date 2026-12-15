import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:smartfit/viewmodels/user_viewmodel.dart';
import 'helpers/mocks.mocks.dart';

void main() {
  late MockFirebaseAuth mockAuth;
  late MockFirebaseFirestore mockFirestore;
  late MockDriveService mockDriveService;
  late MockFirestoreService mockFirestoreService;

  late MockUserCredential mockUserCredential;
  late MockUser mockFirebaseUser;
  late MockCollectionReference<Map<String, dynamic>> mockUsersCollection;
  late MockDocumentReference<Map<String, dynamic>> mockUserDoc;
  late MockDocumentSnapshot<Map<String, dynamic>> mockUserSnapshot;
  late UserViewModel viewModel;

  setUp(() {
    mockAuth = MockFirebaseAuth();
    mockFirestore = MockFirebaseFirestore();
    mockDriveService = MockDriveService();
    mockFirestoreService = MockFirestoreService();

    mockUserCredential = MockUserCredential();
    mockFirebaseUser = MockUser();
    mockUsersCollection = MockCollectionReference();
    mockUserDoc = MockDocumentReference();
    mockUserSnapshot = MockDocumentSnapshot();

    // Default mock behavior
    when(mockAuth.currentUser).thenReturn(null);
    when(mockAuth.authStateChanges()).thenAnswer((_) => const Stream.empty());
    when(mockFirestore.collection('users')).thenReturn(mockUsersCollection);
    when(mockUsersCollection.doc(any)).thenReturn(mockUserDoc);

    viewModel = UserViewModel(
      authInstance: mockAuth,
      firestoreInstance: mockFirestore,
      driveService: mockDriveService,
      firestoreService: mockFirestoreService,
    );
  });

  group('Comprehensive User Flows', () {
    test('Flow 1: Existing User Login (alex@example.com)', () async {
      final email = 'alex@example.com';
      final password = 'password123';
      final uid = 'existing-user-uid';

      // Setup Mock Auth
      when(
        mockAuth.signInWithEmailAndPassword(email: email, password: password),
      ).thenAnswer((_) async => mockUserCredential);
      when(mockUserCredential.user).thenReturn(mockFirebaseUser);
      when(mockFirebaseUser.uid).thenReturn(uid);
      when(mockAuth.currentUser).thenReturn(mockFirebaseUser); // signed in
      when(mockFirebaseUser.email).thenReturn(email);
      when(mockFirebaseUser.displayName).thenReturn(null);

      // Setup Mock Firestore (Profile Exists)
      when(mockUserDoc.get()).thenAnswer((_) async => mockUserSnapshot);
      when(mockUserSnapshot.exists).thenReturn(true);
      when(mockUserSnapshot.data()).thenReturn({
        'name': 'Alex Morgan',
        'age': 25,
        'weight': 80.0,
        'height': 180.0,
        'isMale': true,
        'consentGiven': true,
        // ... other fields
      });

      // Personal Records
      when(
        mockFirestoreService.getPersonalRecords(uid),
      ).thenAnswer((_) async => {'Bench Press': 100.0});
      // History
      when(mockFirestoreService.getHistory(uid)).thenAnswer((_) async => []);

      final success = await viewModel.login(email, password);

      expect(success, true);
      expect(viewModel.user.name, 'Alex Morgan');
      expect(viewModel.isProfileComplete, true);
    });

    test('Flow 2: New User Signup (sam@example.com)', () async {
      final email = 'sam@example.com';
      final password = 'password123';
      final uid = 'new-user-uid';

      // Setup Mock Auth
      when(
        mockAuth.createUserWithEmailAndPassword(
          email: email,
          password: password,
        ),
      ).thenAnswer((_) async => mockUserCredential);
      when(mockUserCredential.user).thenReturn(mockFirebaseUser);
      when(mockFirebaseUser.uid).thenReturn(uid);

      when(mockAuth.signOut()).thenAnswer((_) async {});

      // Stub FirestoreService calls
      when(mockFirestoreService.saveUser(any, uid)).thenAnswer((_) async => {});

      final success = await viewModel.signUp(email, password);

      expect(success, true);
      expect(viewModel.user.email, email);
      // Verify signOut was called so user logs in manually next
      verify(mockAuth.signOut()).called(1);
    });

    test('Flow 3: Google Sign-In (Success & New User Creation)', () async {
      final email = 'google.user@example.com';
      final uid = 'google-uid';
      final displayName = 'Google User';

      // Mock Google Sign In
      // Need to mock GoogleSignInAccount returning authentication
      final mockGoogleUser = MockGoogleSignInAccount();
      final mockGoogleAuth = MockGoogleSignInAuthentication();

      when(mockDriveService.signIn()).thenAnswer((_) async => mockGoogleUser);
      when(
        mockGoogleUser.authentication,
      ).thenAnswer((_) async => mockGoogleAuth);
      when(mockGoogleAuth.accessToken).thenReturn('access_token');
      when(mockGoogleAuth.idToken).thenReturn('id_token');

      // Helper to mock static GoogleAuthProvider usually isn't needed if we trust FirebaseAuth.instance
      // But we are mocking _auth.signInWithCredential
      when(
        mockAuth.signInWithCredential(any),
      ).thenAnswer((_) async => mockUserCredential);

      when(mockUserCredential.user).thenReturn(mockFirebaseUser);
      when(mockFirebaseUser.uid).thenReturn(uid);
      when(mockFirebaseUser.email).thenReturn(email);
      when(mockFirebaseUser.displayName).thenReturn(displayName);

      // Firestore Check: User does NOT exist
      when(mockUserDoc.get()).thenAnswer((_) async => mockUserSnapshot);
      when(mockUserSnapshot.exists).thenReturn(false);

      // Mock Creation calls
      when(mockFirestoreService.saveUser(any, uid)).thenAnswer((_) async => {});
      when(
        mockFirestoreService.getPersonalRecords(uid),
      ).thenAnswer((_) async => {});
      when(mockFirestoreService.getHistory(uid)).thenAnswer((_) async => []);

      // Fix: Mock currentUser to return the signed-in user so loadUserProfile can access it
      when(mockAuth.currentUser).thenReturn(mockFirebaseUser);

      final success = await viewModel.signInWithGoogle();

      expect(success, true);
      expect(viewModel.user.email, email);
      expect(viewModel.user.name, displayName);
      expect(viewModel.isProfileComplete, false); // No age/weight yet
    });
  });
}
