import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/storage/local_store.dart';
import '../domain/auth.dart';

/// Oturumdaki kullanıcı; null ise misafir. Hesaba bağlı tüm provider'lar bunu izler,
/// böylece hesap değişince eski kullanıcının verisi kendiliğinden düşer.
class CurrentUser extends Notifier<AuthUser?> {
  @override
  AuthUser? build() {
    final repo = ref.watch(authRepositoryProvider);
    final sub = repo.changes.listen(_onChange, onError: (_) {});
    ref.onDispose(sub.cancel);
    return repo.currentUser;
  }

  void _onChange(AuthUser? next) {
    final previous = state;
    if (previous?.id == next?.id) return;
    if (previous != null) ref.read(localStoreProvider).clearUserData();
    state = next;
  }
}

final currentUserProvider = NotifierProvider<CurrentUser, AuthUser?>(CurrentUser.new);
