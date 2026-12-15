import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:extension_google_sign_in_as_googleapis_auth/extension_google_sign_in_as_googleapis_auth.dart';
import 'dart:convert';

class DriveService {
  // Scopes required for the app to access Drive
  static const _scopes = <String>[drive.DriveApi.driveFileScope];

  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: _scopes,
    // Manually configured via Firebase Console
    serverClientId:
        '646376601846-35evneg4osvsj0svr5vs3edpodbjvecf.apps.googleusercontent.com',
  );

  /// Authenticates the user and returns the account.
  /// Used for both Drive access and Firebase Authentication.
  Future<GoogleSignInAccount?> signIn() async {
    // Let the ViewModel handle errors so we can show proper feedback
    return await _googleSignIn.signIn();
  }

  /// Authenticates the user and uploads the backup data to Google Drive.
  /// Returns "Success" if successful, or an error message otherwise.
  Future<String> backupData(String fileName, Map<String, dynamic> data) async {
    try {
      // 1. Sign in
      final GoogleSignInAccount? account = await _googleSignIn.signIn();
      if (account == null) {
        return "Sign-in cancelled by user.";
      }

      // 2. Get authenticated HTTP client
      final httpClient = await _googleSignIn.authenticatedClient();
      if (httpClient == null) {
        return "Failed to get authenticated client.";
      }

      // 3. Create Drive API client
      final driveApi = drive.DriveApi(httpClient);

      // 4. Create file metadata
      final fileToUpload = drive.File();
      fileToUpload.name = fileName;
      // Use appDataFolder to keep it hidden, or root to make it visible.
      // Using root for now so user can see it easily as per verification plan.
      // Parents: ['appDataFolder'] would hide it.

      final jsonContent = jsonEncode(data);
      final uploadMedia = drive.Media(
        Stream.value(utf8.encode(jsonContent)),
        jsonContent.length,
      );

      // 5. Upload
      await driveApi.files.create(fileToUpload, uploadMedia: uploadMedia);

      return "Success";
    } catch (e) {
      print('Drive Backup Error: $e');
      return "Backup Error: $e";
    }
  }

  /// Sign out (optional helper)
  Future<void> signOut() async {
    await _googleSignIn.signOut();
  }
}
