import 'package:flutter/foundation.dart';

import '../../../../core/widgets/user_photo.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/load_status.dart';
import '../../../auth/presentation/viewmodels/auth_viewmodel.dart';
import '../../data/profile_models.dart';
import '../../data/profile_repository.dart';

/// Estado + lógica da tela "Perfil" (1f). Carrega o resumo do perfil
/// (`GET /api/reports/me/profile-summary`) e expõe as ações que mexem no
/// usuário logado (editar nome/Pix, trocar senha, trocar foto) — cada uma
/// delas, quando bem-sucedida, também atualiza a sessão guardada em
/// [AuthViewModel] pra tela refletir o dado novo sem precisar deslogar.
class ProfileViewModel extends ChangeNotifier {
  ProfileViewModel({required AuthViewModel authViewModel, ProfileRepository? repository})
      : _authViewModel = authViewModel,
        _repository = repository ?? ProfileRepository() {
    load();
  }

  final AuthViewModel _authViewModel;
  final ProfileRepository _repository;
  bool _disposed = false;

  LoadStatus status = LoadStatus.loading;
  String? errorMessage;
  ProfileSummary? summary;

  bool savingProfile = false;
  String? profileError;

  bool savingPassword = false;
  String? passwordError;

  bool uploadingPhoto = false;
  String? photoError;

  /// Incrementado a cada upload de foto bem-sucedido — a URL do avatar é
  /// sempre a mesma (`{baseUrl}/avatars/{userId}.jpg`), então isso vira um
  /// cache-buster (`?v=N`) pra forçar `Image.network` a buscar de novo em
  /// vez de mostrar a foto antiga em cache.
  int avatarVersion = 0;

  /// [silent]: recarrega sem voltar pra `loading` e, se falhar, mantém o
  /// resumo atual — usado quando a aba ganha foco e no pull-to-refresh.
  Future<void> load({bool silent = false}) async {
    if (!silent) {
      status = LoadStatus.loading;
      errorMessage = null;
      notifyListeners();
    }

    try {
      summary = await _repository.fetchSummary();
      errorMessage = null;
      status = LoadStatus.loaded;
    } catch (e) {
      if (!silent || status != LoadStatus.loaded) {
        errorMessage = e is ApiException ? e.message : 'Não foi possível carregar seu perfil.';
        status = LoadStatus.error;
      }
    }
    _safeNotify();
  }

  /// Recarrega sem piscar quando já há dado. "panelas" e "movimentados"
  /// mudam com qualquer panela criada/despesa lançada em outra aba — o
  /// `RootShell` chama isto quando a aba Perfil ganha foco.
  Future<void> refresh() => load(silent: status == LoadStatus.loaded);

  Future<bool> updateProfile({required String nome, String? chavePix}) async {
    savingProfile = true;
    profileError = null;
    notifyListeners();

    try {
      final result = await _repository.updateProfile(nome: nome, chavePix: chavePix);
      await _authViewModel.updateSession(result);
      return true;
    } catch (e) {
      profileError = e is ApiException ? e.message : 'Não foi possível salvar as alterações.';
      return false;
    } finally {
      savingProfile = false;
      _safeNotify();
    }
  }

  Future<bool> updatePassword({required String senhaAtual, required String novaSenha}) async {
    savingPassword = true;
    passwordError = null;
    notifyListeners();

    try {
      await _repository.updatePassword(senhaAtual: senhaAtual, novaSenha: novaSenha);
      // O endpoint só confirma sucesso (não devolve usuário/token novos) —
      // reflete `passwordChangedAt` localmente pra "Senha" já mostrar
      // "Alterada agora" sem esperar o próximo login.
      final current = _authViewModel.user;
      if (current != null) {
        await _authViewModel.updateUser(current.copyWith(passwordChangedAt: DateTime.now()));
      }
      return true;
    } catch (e) {
      passwordError = e is ApiException ? e.message : 'Não foi possível trocar a senha.';
      return false;
    } finally {
      savingPassword = false;
      _safeNotify();
    }
  }

  Future<bool> uploadPhoto({required Uint8List bytes, required String filename}) async {
    uploadingPhoto = true;
    photoError = null;
    notifyListeners();

    try {
      await _repository.uploadPhoto(bytes: bytes, filename: filename);
      avatarVersion++;
      // O topo do Saldo também mostra a foto: avisa todo mundo.
      ProfilePhoto.bump();
      return true;
    } catch (e) {
      photoError = e is ApiException ? e.message : 'Não foi possível atualizar a foto.';
      return false;
    } finally {
      uploadingPhoto = false;
      _safeNotify();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  void _safeNotify() {
    if (!_disposed) notifyListeners();
  }
}
