# 🌟 Kouture : Liste des Fonctionnalités

Kouture est une marketplace de mode haut de gamme connectant clients et couturiers talentueux. Voici un récapitulatif complet des fonctionnalités implémentées.

---

## 👤 Authentification & Profil
- **Inscription Multi-rôles** : Choix entre le rôle "Client" ou "Couturier" lors de la création du compte.
- **Sécurité OTP** : Authentification robuste via numéro de téléphone (Firebase Auth).
- **Google Sign-In** : Connexion rapide en un clic.
- **Profil Personnalisé** : 
  - Édition du nom, bio, et photo de profil.
  - Gestion des informations de contact.
  - Mode "Couturier" avec galerie de créations et spécialités.

---

## 🛍️ Expérience Client
- **Catalogue Premium** : Navigation fluide dans une collection de produits triés sur le volet.
- **Filtres Intelligents** : Recherche par type (Prêt-à-porter vs Sur mesure).
- **Système de Favoris** : Possibilité de "liker" des produits pour les retrouver plus tard.
- **Détails de Produit** : Vue immersive avec images, description détaillée et options.
- **Prise de Rendez-vous** : Système de réservation pour les confections sur mesure.
- **Suivi de Commande** : Interface "Timeline" pour suivre chaque étape de la fabrication en temps réel.

---

## ✂️ Espace Couturier (Dashboard)
- **Gestion des Commandes** : Tableau de bord centralisé pour voir les commandes en attente, en cours et terminées.
- **Mise à jour de Statut** : Capacité à changer l'état d'une commande (Confirmée -> En cours -> Essayage -> Terminée).
- **Cahier de Mesures Digital** : Stockage sécurisé des mesures de chaque client pour un travail précis.
- **Statistiques de Vente** : Suivi du revenu total et du volume de commandes traitées.
- **Gestion de Catalogue** : Ajout et modification de produits avec upload d'images.

---

## 💳 Système de Paiement (Aangaraa Pay)
- **Multi-opérateurs** : Support intégré pour **MTN Mobile Money** (MOMO) et **Orange Money**.
- **Flux Sécurisé** : Redirection vers le portail sécurisé d'Aangaraa Pay.
- **Confirmation en Temps Réel** : Système de polling intelligent qui valide le paiement dès que l'utilisateur revient dans l'application.
- **Reçu Numérique** : Génération d'une preuve de paiement détaillée après chaque transaction réussie.
- **Logique d'Escrow** : Protection des fonds jusqu'à la validation des étapes clés du projet.

---

## 📸 Communication & Médias
- **Journal de Bord Interactif** : Fil d'actualité partagé pour chaque commande.
- **Messagerie Instantanée** : Envoi de messages texte entre le client et le couturier au sein d'une commande.
- **Preuve Photo** : Les couturiers peuvent envoyer des photos de l'avancement du vêtement directement via la caméra du smartphone (Upload Storage).

---

## 🛠️ Infrastructure Technique
- **Mode Offline** : Détection intelligente de la connexion internet avec message d'alerte.
- **Cloud Functions** : Logique backend sécurisée pour les webhooks de paiement.
- **Real-time Database** : Synchronisation instantanée via Firebase Firestore.
- **Design Système** : Interface "Luxury Dark Mode" responsive sur tous types d'écrans.
