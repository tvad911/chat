import 'package:get_it/get_it.dart';
import 'package:client/data/local/secure_storage.dart';
import 'package:client/data/local/database/app_database.dart';
import 'package:client/data/local/database/daos/message_dao.dart';
import 'package:client/data/local/database/daos/contact_dao.dart';
import 'package:client/data/local/database/daos/key_dao.dart';
import 'package:client/data/remote/api_client.dart';
import 'package:client/data/remote/websocket_service.dart';
import 'package:client/data/remote/grpc_channel.dart';
import 'package:client/data/remote/grpc_services.dart';
import 'package:client/data/repositories/auth_repository.dart';
import 'package:client/data/repositories/chat_repository.dart';
import 'package:client/data/repositories/contact_repository.dart';
import 'package:client/crypto/key_manager.dart';
import 'package:client/crypto/session_manager.dart';
import 'package:client/crypto/encrypted_chat_service.dart';
import 'package:client/presentation/blocs/chat/chat_bloc.dart';
import 'package:client/presentation/blocs/contacts/contact_bloc.dart';

final getIt = GetIt.instance;

/// Setup all dependency injections.
Future<void> setupDI() async {
  // ─── Infrastructure ─────────────────────
  getIt.registerLazySingleton<SecureStorageService>(() => SecureStorageService());
  getIt.registerLazySingleton<ApiClient>(() => ApiClient());
  getIt.registerLazySingleton<WebSocketService>(() => WebSocketService());

  // ─── gRPC ────────────────────────────────
  getIt.registerLazySingleton<GrpcChannel>(() => GrpcChannel());
  getIt.registerLazySingleton<GrpcServices>(
    () => GrpcServices(grpcChannel: getIt<GrpcChannel>()),
  );

  // ─── Encrypted Database ─────────────────
  final db = AppDatabase(secureStorage: getIt<SecureStorageService>());
  await db.open();
  getIt.registerSingleton<AppDatabase>(db);

  getIt.registerLazySingleton<MessageDao>(() => MessageDao(getIt<AppDatabase>()));
  getIt.registerLazySingleton<ContactDao>(() => ContactDao(getIt<AppDatabase>()));
  getIt.registerLazySingleton<KeyDao>(() => KeyDao(getIt<AppDatabase>()));

  // ─── Crypto ─────────────────────────────
  final keyManager = KeyManager();
  await keyManager.initialize();
  getIt.registerSingleton<KeyManager>(keyManager);

  final sessionManager = SessionManager(keyManager: keyManager);
  await sessionManager.initialize();
  getIt.registerSingleton<SessionManager>(sessionManager);

  getIt.registerLazySingleton<EncryptedChatService>(
    () => EncryptedChatService(
      sessionManager: getIt<SessionManager>(),
      ws: getIt<WebSocketService>(),
      api: getIt<ApiClient>(),
    ),
  );

  // ─── Repositories ───────────────────────
  getIt.registerLazySingleton<AuthRepository>(
    () => AuthRepository(
      api: getIt<ApiClient>(),
      storage: getIt<SecureStorageService>(),
    ),
  );
  getIt.registerLazySingleton<ChatRepository>(
    () => ChatRepository(
      messageDao: getIt<MessageDao>(),
      encryptedChat: getIt<EncryptedChatService>(),
    ),
  );
  getIt.registerLazySingleton<ContactRepository>(
    () => ContactRepository(
      contactDao: getIt<ContactDao>(),
      api: getIt<ApiClient>(),
    ),
  );

  // ─── BLoCs ──────────────────────────────
  getIt.registerFactory<ChatBloc>(
    () => ChatBloc(chatRepository: getIt<ChatRepository>()),
  );
  getIt.registerFactory<ContactBloc>(
    () => ContactBloc(contactRepository: getIt<ContactRepository>()),
  );

  // ─── Start E2EE listener ────────────────
  getIt<EncryptedChatService>().startListening();
}
