import 'dart:async';
import 'dart:io';

import 'package:manga_app/providers/anilist_provider.dart';
import 'package:manga_app/manga_sama_provider.dart';

enum ErrorType {
  noConnection,
  timeout,
  serverUnreachable,
  tlsError,
  httpError,
  anilistLimit,
  anilistSessionExpired,
  invalidJson,
  invalidHtml,
  mangaNotFound,
  noChapters,
  imageUnavailable,
  invalidSourceUrl,
  unknown,
}

class AppError implements Exception {
  final ErrorType type;
  final String? technicalDetails;
  final int? statusCode;

  AppError(this.type, {this.technicalDetails, this.statusCode});

  String get userMessage {
    switch (type) {
      case ErrorType.noConnection:
        return 'Pas de connexion internet. Vérifiez votre réseau.';
      case ErrorType.timeout:
        return 'Le serveur met trop de temps à répondre. Réessayez plus tard.';
      case ErrorType.serverUnreachable:
        return 'Le serveur est actuellement inaccessible.';
      case ErrorType.tlsError:
        return 'Problème de sécurité avec le serveur.';
      case ErrorType.httpError:
        return 'Erreur du serveur (Code $statusCode).';
      case ErrorType.anilistLimit:
        return 'Trop de requêtes vers AniList. Veuillez patienter.';
      case ErrorType.anilistSessionExpired:
        return 'Votre session AniList a expiré. Veuillez vous reconnecter.';
      case ErrorType.invalidJson:
      case ErrorType.invalidHtml:
        return 'Les données reçues du serveur sont illisibles.';
      case ErrorType.mangaNotFound:
        return 'Ce manga est introuvable sur la source actuelle.';
      case ErrorType.noChapters:
        return 'Aucun chapitre disponible pour ce manga.';
      case ErrorType.imageUnavailable:
        return 'Impossible de charger l\'image.';
      case ErrorType.invalidSourceUrl:
        return 'L\'URL de la source est invalide.';
      case ErrorType.unknown:
        return 'Une erreur inattendue est survenue.';
    }
  }

  @override
  String toString() {
    return userMessage; // Simplifies showing errors in UI directly via toString() for now, though .userMessage is better.
  }
}

class ErrorHandler {
  static AppError handle(dynamic error) {
    if (error is AppError) {
      return error;
    }

    if (error is AnilistException) {
      final message = error.message.toLowerCase();
      if (message.contains('limite')) return AppError(ErrorType.anilistLimit);
      if (error.statusCode == 401) {
        return AppError(ErrorType.anilistSessionExpired);
      }
      if (message.contains('invalide')) return AppError(ErrorType.invalidJson);
      if (message.contains('connexion')) {
        return AppError(
          ErrorType.noConnection,
          technicalDetails: error.message,
        );
      }
      if (message.contains('ne répond pas')) {
        return AppError(ErrorType.timeout, technicalDetails: error.message);
      }
      return AppError(
        ErrorType.httpError,
        statusCode: error.statusCode,
        technicalDetails: error.message,
      );
    }

    if (error is MangaProviderException) {
      switch (error.failure) {
        case MangaProviderFailure.unreachable:
          return AppError(ErrorType.serverUnreachable);
        case MangaProviderFailure.timeout:
          return AppError(ErrorType.timeout);
        case MangaProviderFailure.invalidCertificate:
          return AppError(ErrorType.tlsError);
        case MangaProviderFailure.unrecognizedStructure:
          return AppError(ErrorType.invalidHtml);
        case MangaProviderFailure.invalidSourceUrl:
          return AppError(ErrorType.invalidSourceUrl);
        default:
          return AppError(
            ErrorType.httpError,
            statusCode: error.statusCode,
            technicalDetails: error.message,
          );
      }
    }

    if (error is SocketException) {
      return AppError(ErrorType.noConnection, technicalDetails: error.message);
    }

    if (error is TimeoutException) {
      return AppError(ErrorType.timeout, technicalDetails: error.message);
    }

    if (error is FormatException) {
      return AppError(ErrorType.invalidJson, technicalDetails: error.message);
    }

    if (error is HandshakeException || error is CertificateException) {
      return AppError(ErrorType.tlsError, technicalDetails: error.toString());
    }

    // Default catch-all
    return AppError(ErrorType.unknown, technicalDetails: error.toString());
  }
}
