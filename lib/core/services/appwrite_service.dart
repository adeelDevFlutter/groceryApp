

// lib/core/services/appwrite_service.dart
import 'package:appwrite/appwrite.dart';

class AppwriteService {
  static const String endpoint = 'https://fra.cloud.appwrite.io/v1';
  static const String projectId = '6a14bcf800093850cd34';

  static late final Client client;
  static late final Databases databases;
  static late final Storage storage;
  static late final Account account; // 1. Add the Account Service
  static late final Functions functions; // FIX 37: delete-appwrite-user

  // init() aik dafa hi chalta hai — dobara call ho (jaise
  // AppwriteAuthService.ensureReady se) to wahi Future milta hai,
  // late final fields dobara assign nahi hote (warna crash).
  // Login AppwriteService.init() ke background mein chalne ke
  // dauran bhi ho sakta hai, is liye session banane se pehle
  // ensureReady() ka wait karna zaroori hai.
  static Future<void>? _initFuture;

  static Future<void> init() {
    _initFuture ??= _initImpl();
    return _initFuture!;
  }

  static Future<void> ensureReady() => init();

  // Call this once in main() before runApp()
  static Future<void> _initImpl() async {
    client = Client()
      ..setEndpoint(endpoint)
      ..setProject(projectId);

    databases = Databases(client);
    storage = Storage(client);
    account = Account(client); // 2. Initialize Account
    functions = Functions(client); // FIX 37: delete-appwrite-user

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
