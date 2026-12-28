import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/user_profile_model.dart';

abstract class AuthRemoteDataSource {
  Stream<AuthState> watchAuthState();
  User? getCurrentAuthUser();
  Future<UserProfileModel?> getUserProfile(String userId);
  Future<UserProfileModel> upsertUserProfile(UserProfileModel model);
  Future<AuthResponse> signInWithEmail({
    required String email,
    required String password,
  });
  Future<AuthResponse> signUpWithEmail({
    required String email,
    required String password,
  });
  Future<void> signInWithGoogle();
  Future<void> signOut();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  AuthRemoteDataSourceImpl({
    required SupabaseClient supabaseClient,
    String googleWebClientId = '',
    String googleIosClientId = '',
  }) : _client = supabaseClient,
       _googleWebClientId = googleWebClientId,
       _googleIosClientId = googleIosClientId;

  final SupabaseClient _client;
  final String _googleWebClientId;
  final String _googleIosClientId;

  GoogleSignIn _createGoogleSignIn() {
    final iosClientId =
        !kIsWeb && Platform.isIOS && _googleIosClientId.isNotEmpty
        ? _googleIosClientId
        : null;
    return GoogleSignIn(
      clientId: iosClientId,
      serverClientId: _googleWebClientId.isNotEmpty ? _googleWebClientId : null,
    );
  }

  @override
  Stream<AuthState> watchAuthState() {
    return _client.auth.onAuthStateChange;
  }

  @override
  User? getCurrentAuthUser() {
    return _client.auth.currentUser;
  }

  @override
  Future<UserProfileModel?> getUserProfile(String userId) async {
    final response = await _client
        .from('users')
        .select()
        .eq('id', userId)
        .maybeSingle();

    if (response == null) {
      return null;
    }

    final currentUser = _client.auth.currentUser;
    return UserProfileModel.fromRemote(
      response,
      email: currentUser?.id == userId ? currentUser?.email : null,
    );
  }

  @override
  Future<UserProfileModel> upsertUserProfile(UserProfileModel model) async {
    final payload = model.toRemoteMap();
    final response = await _client
        .from('users')
        .upsert(payload)
        .select()
        .single();

    return UserProfileModel.fromRemote(response, email: model.email);
  }

  @override
  Future<AuthResponse> signInWithEmail({
    required String email,
    required String password,
  }) async {
    return _client.auth.signInWithPassword(email: email, password: password);
  }

  @override
  Future<AuthResponse> signUpWithEmail({
    required String email,
    required String password,
  }) async {
    return _client.auth.signUp(email: email, password: password);
  }

  @override
  Future<void> signInWithGoogle() async {
    if (_googleWebClientId.isEmpty) {
      throw const AuthException(
        'Falta configurar GOOGLE_WEB_CLIENT_ID en las variables de entorno.',
      );
    }

    final googleSignIn = _createGoogleSignIn();
    final googleUser = await googleSignIn.signIn();
    if (googleUser == null) {
      return;
    }

    final googleAuth = await googleUser.authentication;
    final idToken = googleAuth.idToken;
    if (idToken == null) {
      throw const AuthException('No se pudo obtener el ID Token de Google.');
    }

    await _client.auth.signInWithIdToken(
      provider: OAuthProvider.google,
      idToken: idToken,
      accessToken: googleAuth.accessToken,
    );
  }

  @override
  Future<void> signOut() async {
    try {
      final googleSignIn = _createGoogleSignIn();
      if (await googleSignIn.isSignedIn()) {
        await googleSignIn.signOut();
      }
    } catch (_) {
      // No bloquear el cierre de sesión en Supabase si GoogleSignIn falla.
    }
    await _client.auth.signOut();
  }
}
