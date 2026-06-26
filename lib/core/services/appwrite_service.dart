// // lib/core/services/appwrite_service.dart
// import 'package:appwrite/appwrite.dart';

// class AppwriteService {
//   static const String endpoint = 'https://fra.cloud.appwrite.io/v1';
//   static const String projectId = '6a14bcf800093850cd34';

//   static late final Client client;
//   static late final Databases databases;
//   static late final Storage storage;

//   // Call this once in main() before runApp()
//   static void init() {
//     client = Client()
//       ..setEndpoint(endpoint)
//       ..setProject(projectId);

//     databases = Databases(client);
//     storage = Storage(client);
//   }
// }

// lib/core/services/appwrite_service.dart
import 'package:appwrite/appwrite.dart';

class AppwriteService {
  static const String endpoint = 'https://fra.cloud.appwrite.io/v1';
  static const String projectId = '6a14bcf800093850cd34';

  static late final Client client;
  static late final Databases databases;
  static late final Storage storage;
  static late final Account account; // 1. Add the Account Service

  // Call this once in main() before runApp()
  static Future<void> init() async {
    client = Client()
      ..setEndpoint(endpoint)
      ..setProject(projectId);

    databases = Databases(client);
    storage = Storage(client);
    account = Account(client); // 2. Initialize Account

    // 3. Establish an anonymous guest session token
    try {
      // Check if a session already exists on this device
      await account.getSession(sessionId: 'current');
    } catch (e) {
      // If no session exists, create an anonymous session
      // This tells Appwrite's server that this guest device is safe to receive data
      try {
        await account.createAnonymousSession();
        print("Successfully created Appwrite Anonymous Session.");
      } catch (sessionError) {
        print("Failed to create session: $sessionError");
      }
    }
  }
}
