// lib/appcore/utils/encryption_utils.dart
import 'dart:convert';
import 'package:encrypt/encrypt.dart' as encrypt_pkg;
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class EncryptionUtils {
  EncryptionUtils._();

  // Get encryption key from .env
  static final String _encryptionKey = 
      dotenv.env['ENCRYPTION_KEY'] ?? 'X7k2Pz9Qm3L8sR1T4v6W0yZaBcDeFgHj';

  /// Encrypt data (Map -> "IV:ciphertext" string)
  static String encrypt(Map<String, dynamic> data) {
    try {
      // Convert map to JSON string
      final jsonString = jsonEncode(data);
      
      // Create encryption key (32 bytes for AES-256)
      final key = encrypt_pkg.Key.fromUtf8(_encryptionKey.padRight(32).substring(0, 32));
      
      // Generate random IV (16 bytes)
      final iv = encrypt_pkg.IV.fromSecureRandom(16);
      
      // Create encrypter
      final encrypter = encrypt_pkg.Encrypter(
        encrypt_pkg.AES(key, mode: encrypt_pkg.AESMode.cbc),
      );
      
      // Encrypt
      final encrypted = encrypter.encrypt(jsonString, iv: iv);
      
      // Return "IV:ciphertext" format
      final result = '${iv.base64}:${encrypted.base64}';
      
      debugPrint('🔐 Encrypted data');
      return result;
    } catch (e) {
      debugPrint('❌ Encryption error: $e');
      rethrow;
    }
  }

  /// Decrypt data ("IV:ciphertext" string -> Map)
  static Map<String, dynamic> decrypt(String encryptedData) {
    try {
      // Split "IV:ciphertext"
      final parts = encryptedData.split(':');
      if (parts.length != 2) {
        throw Exception('Invalid encrypted data format');
      }

      final ivBase64 = parts[0];
      final ciphertextBase64 = parts[1];

      // Create encryption key
      final key = encrypt_pkg.Key.fromUtf8(_encryptionKey.padRight(32).substring(0, 32));
      
      // Parse IV
      final iv = encrypt_pkg.IV.fromBase64(ivBase64);
      
      // Create encrypter
      final encrypter = encrypt_pkg.Encrypter(
        encrypt_pkg.AES(key, mode: encrypt_pkg.AESMode.cbc),
      );
      
      // Decrypt
      final encrypted = encrypt_pkg.Encrypted.fromBase64(ciphertextBase64);
      final decrypted = encrypter.decrypt(encrypted, iv: iv);
      
      // Parse JSON
      final result = jsonDecode(decrypted) as Map<String, dynamic>;
      
      debugPrint('🔓 Decrypted data');
      return result;
    } catch (e) {
      debugPrint('❌ Decryption error: $e');
      rethrow;
    }
  }

  /// Encrypt a simple string (for backward compatibility)
  static String encryptString(String plaintext) {
    try {
      final key = encrypt_pkg.Key.fromUtf8(_encryptionKey.padRight(32).substring(0, 32));
      final iv = encrypt_pkg.IV.fromSecureRandom(16);
      final encrypter = encrypt_pkg.Encrypter(
        encrypt_pkg.AES(key, mode: encrypt_pkg.AESMode.cbc),
      );
      
      final encrypted = encrypter.encrypt(plaintext, iv: iv);
      return '${iv.base64}:${encrypted.base64}';
    } catch (e) {
      debugPrint('❌ String encryption error: $e');
      rethrow;
    }
  }

  /// Decrypt a simple string (for backward compatibility)
  static String decryptString(String encryptedData) {
    try {
      final parts = encryptedData.split(':');
      if (parts.length != 2) {
        throw Exception('Invalid encrypted data format');
      }

      final key = encrypt_pkg.Key.fromUtf8(_encryptionKey.padRight(32).substring(0, 32));
      final iv = encrypt_pkg.IV.fromBase64(parts[0]);
      final encrypter = encrypt_pkg.Encrypter(
        encrypt_pkg.AES(key, mode: encrypt_pkg.AESMode.cbc),
      );
      
      final encrypted = encrypt_pkg.Encrypted.fromBase64(parts[1]);
      return encrypter.decrypt(encrypted, iv: iv);
    } catch (e) {
      debugPrint('❌ String decryption error: $e');
      rethrow;
    }
  }
}