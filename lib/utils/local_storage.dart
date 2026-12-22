import 'local_storage_stub.dart'
    if (dart.library.html) 'local_storage_web.dart'
    if (dart.library.io) 'local_storage_io.dart' as impl;

Future<String?> readStorage(String key) => impl.readStorage(key);

Future<bool> writeStorage(String key, String value) =>
    impl.writeStorage(key, value);

Future<bool> removeStorage(String key) => impl.removeStorage(key);