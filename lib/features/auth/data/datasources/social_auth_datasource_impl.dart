import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:auth_flow_app/core/error/exceptions.dart';
import 'package:auth_flow_app/features/auth/data/models/user_model.dart';
import 'package:auth_flow_app/features/auth/data/datasources/social_auth_datasource.dart';
import 'package:auth_flow_app/core/network/supabase/auth_client.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show OAuthProvider;

class SocialAuthDataSourceImpl implements SocialAuthDataSource {
  final AuthClient _authClient;
  final GoogleSignIn _googleSignIn = GoogleSignIn.instance;

  SocialAuthDataSourceImpl(this._authClient);

  bool _isGoogleSignInInitialized = false;
  String? _rawNonce;

  String _generateNonce([int length = 32]) {
    const charset =
        '0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._';
    final random = Random.secure();
    return List.generate(
      length,
      (_) => charset[random.nextInt(charset.length)],
    ).join();
  }

  String _sha256ofString(String input) {
    return sha256.convert(utf8.encode(input)).toString();
  }

  Future<void> _initializeGoogleSignIn() async {
    if (_isGoogleSignInInitialized) return;

    // Generate the raw nonce once per app session and hash it for Google.
    _rawNonce = _generateNonce();
    final hashedNonce = _sha256ofString(_rawNonce!);

    await _googleSignIn.initialize(
      clientId:
          '585972435769-9igsfk2fc54ct79j5sn12hkpihcl6ocu.apps.googleusercontent.com',
      serverClientId:
          '585972435769-inmdssl6vej00074ut3j5ql1li737prj.apps.googleusercontent.com',
      nonce: hashedNonce,
    );
    _isGoogleSignInInitialized = true;
  }

  @override
  Future<UserModel> signInWithGoogle() async {
    try {
      await _initializeGoogleSignIn();
      final GoogleSignInAccount googleUser = await _googleSignIn.authenticate();

      final idToken = googleUser.authentication.idToken;
      if (idToken == null) {
        throw AuthException('Google sign in failed');
      }

      final authResponse = await _authClient.signInWithIdToken(
        provider: OAuthProvider.google,
        idToken: idToken,
        nonce:
            _rawNonce, // raw nonce — Supabase hashes it to compare against id_token's nonce claim
      );

      if (authResponse.user == null) {
        throw AuthException('Google sign in failed');
      }
      return UserModel.fromUser(authResponse.user!);
    } on AuthException {
      rethrow;
    } catch (e) {
      throw ServerException('Failed to sign in with Google: ${e.toString()}');
    }
  }

  @override
  Future<UserModel> signInWithApple() async {
    try {
      throw UnimplementedError('signInWithApple not implemented yet');
    } on AuthException {
      rethrow;
    } catch (e) {
      throw ServerException('Failed to sign in with Apple: ${e.toString()}');
    }
  }

  @override
  Future<UserModel> signInWithGitHub() async {
    try {
      throw UnimplementedError('signInWithGitHub not implemented yet');
    } on AuthException {
      rethrow;
    } catch (e) {
      throw ServerException('Failed to sign in with GitHub: ${e.toString()}');
    }
  }
}
