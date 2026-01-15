# Terroir App

## Description

Plateforme de mise en relation pour la distribution de produits du terroir, à l'intersection entre Uber Eats et BlaBlaCar.

## Stack Technique

- **Langage :** Dart (Flutter)
- **Base de données :** Supabase
- **Intelligence artificielle :** à décider

## Plateformes Cibles

- Application mobile
  - Android (première version)
  - iOS (dans un second temps)

# Document de conception — Terroir App

## 1. Présentation générale

**Nom de l’application :** Terroir App  
**Objectif :** Plateforme de mise en relation pour la distribution de produits du terroir  
**Positionnement :** Intersection entre Uber Eats et BlaBlaCar appliquée aux produits du terroir  

## 2. Plateformes cibles

- Application mobile
  - Android (première version)
  - iOS (dans un second temps)

## 3. Stack technique

- Langage : Dart (Flutter)
- Base de données : Supabase
- Intelligence artificielle : à décider

## 4. Types de produits autorisés

- Produits secs
- Légumes
- Produits déjà emballés

**Produits exclus :**
- Produits frais

## 5. Acteurs du système

- Consommateur final (utilisateur)
- Agriculteur (producteur)
- Livreurs (collecte et distribution)
- Agents en agence
- Relais de distribution

## 6. Flux de commande global

### 6.1 Phase de commande

- Le consommateur final passe commande le week-end via l’application

### 6.2 Phase logistique (en semaine)

#### Étape 1 : Mise en stock chez le producteur
- Le producteur dépose les produits dans un hangar
- Chaque lot est étiqueté avec un QR code
- Le producteur scanne les QR codes pour enregistrer les stocks

#### Étape 2 : Collecte par le livreur
- Le livreur récupère les produits au hangar
- Le livreur scanne les QR codes lors de la prise en charge
- Cette action permet de tracer le transfert de responsabilité

#### Étape 3 : Réception en agence
- Les produits sont livrés à l’agence
- Des agents en agence préparent les commandes finales
- Les commandes sont réétiquetées avec de nouveaux QR codes
- Les agents scannent les nouveaux QR codes

#### Étape 4 : Livraison vers les relais
- De nouveaux livreurs prennent en charge les commandes
- Les livreurs déposent les commandes dans les relais
- Les QR codes sont scannés à la dépose en relais

#### Étape 5 : Retrait par l’utilisateur final
- L’utilisateur se rend au relais
- Il récupère sa commande
- Il scanne le QR code pour confirmer la réception

## 7. Suivi et traçabilité

- Chaque scan de QR code permet à la plateforme :
  - De localiser la marchandise
  - De connaître l’état d’avancement de la commande
  - D’assurer une traçabilité complète du producteur au consommateur

---

## 8. Structure des bases de données

### 8.1 Base de données Utilisateurs

Base de données dédiée à la gestion de tous les utilisateurs de la plateforme.

#### Champs principaux :
- ID utilisateur
- Nom / Prénom
- Coordonnées (email, téléphone, etc.)
- Localisation (commune, coordonnées GPS, etc.)
- Rôle(s) de l’utilisateur dans la chaîne logistique

#### Rôles possibles :
- Consommateur
- Producteur
- Livreur
- Agent
- Relais

Un utilisateur peut sélectionner **un ou plusieurs rôles** lors de l’inscription.

#### Champs spécifiques aux livreurs :
- Trajets quotidiens
- Zones de déplacement habituelles

Ces informations permettent de :
- Identifier si un livreur peut effectuer un détour
- Proposer des missions de livraison pertinentes

---

### 8.2 Base de données Produits

Base de données dédiée à la gestion des produits du terroir proposés sur la plateforme.

#### Champs principaux :
- ID produit
- Nom du produit
- ID ou nom du producteur (clé de liaison avec la base utilisateurs)
- Quantité disponible
- Prix
- Unité de vente :
  - Kilogramme
  - Botte
  - Unité
  - Autre selon le produit

---

### 8.3 Base de données Commandes

Base de données dédiée à la gestion des commandes passées par les consommateurs.

#### Champs principaux :
- ID commande
- Numéro de commande (identifiant unique)
- ID utilisateur (consommateur ayant passé la commande)
- Statut de la commande

#### Détail des commandes :
- Liste des items de la commande :
  - ID produit
  - Quantité commandée

---

## 9. Pages et interfaces de l’application

### 9.1 Page de login

- Page d’authentification classique
- Renseignements :
  - Email
  - Mot de passe

---

### 9.2 Page de sign-in (inscription)

- Création de compte utilisateur
- Informations demandées :
  - Email
  - Mot de passe
  - Sélection d’un ou plusieurs rôles
  - Localisation de l’utilisateur

#### Champs spécifiques si rôle livreur sélectionné :
- Trajets habituels
- Disponibilités

---

### 9.3 Page dashboard

- Page d’accueil après connexion
- Contenu personnalisé en fonction du ou des rôles
- Les éléments du dashboard seront définis ultérieurement

---

### 9.4 Page Consommateur

#### Onglet Market
- Accessible le week-end
- Consultation des produits disponibles
- Création et validation de la commande

#### Onglet Suivi de commande
- Suivi en temps réel de l’état de la commande
- Visualisation des étapes logistiques

---

### 9.5 Page Producteur

#### Onglet Mes stocks
- Ajout de nouveaux produits
- Modification des quantités disponibles
- Gestion des stocks existants

#### Onglet À livrer
- Récapitulatif de la commande hebdomadaire
- Génération et récupération des QR codes
- Validation de la préparation des stocks à livrer

---

### 9.6 Page Livraison (Livreur)

#### Onglet Missions
- Proposition de missions pertinentes basées sur les trajets du livreur
- Possibilité :
  - D’accepter ou refuser une mission
  - De valider les différentes étapes de livraison
- Scan de QR codes lors des prises en charge et dépôts

---

### 9.7 Page Agence

- Liste des commandes à préparer
- Liste des commandes déjà préparées
- Validation des étapes via scan de QR codes
- Réétiquetage des commandes

---

### 9.8 Page Relais

#### Onglet Commandes à délivrer
- Liste des commandes en attente de retrait
- Validation de la remise via scan de QR code

---

## 10. Système de scan de QR code commun

- Présent sur toutes les pages concernées
- Permet :
  - La traçabilité des produits
  - La validation des étapes logistiques
  - Le suivi en temps réel par la plateforme

---

## 11. Fonctionnalités et évolutions à ajouter ultérieurement

### 11.1 Paiement et rémunération
- Système de paiement pour les consommateurs
- Gestion de la rémunération :
  - Des producteurs
  - Des livreurs
  - Des agents
  - Des relais
- Répartition automatique des revenus entre les acteurs de la chaîne

### 11.2 Algorithme de matching des livreurs
- Optimisation de l’attribution des missions
- Prise en compte :
  - Des trajets déclarés
  - Des détours acceptables
  - Des disponibilités
  - Des volumes à transporter

### 11.3 Aspects juridiques
- Statut des livreurs
- Responsabilité des acteurs
- Conditions générales d’utilisation
- Conformité réglementaire (transport, alimentation, données personnelles)

### 11.4 Extension aux produits frais
- Étude de faisabilité logistique
- Contraintes de conservation et de transport
- Adaptation des processus existants

# Pour le dev

flutter run -d chrome --web-port=8080