/// Usuário autenticado, independente do SDK do Firebase.
///
/// As Views e os ViewModels usam este modelo em vez de `User` do
/// firebase_auth, o que permite testar o app com versões falsas.
class AppUser {
  final String uid;
  final String? email;
  final String? displayName;

  const AppUser({required this.uid, this.email, this.displayName});
}
