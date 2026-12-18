/// Énumérations du diagramme de classes (objectif 04).
enum Langue { fr, ar }

enum StatutProfil { enAttente, valide, refuse, suspendu }

enum StatutAvis { publie, masque }

enum StatutRdv { enAttente, accepte, refuse }

enum StatutSignalement { ouvert, traite }

enum Canal { appel, whatsapp }

enum CibleType { profil, avis }

enum Decision { ignorer, masquer, suspendre }

/// Résultat d'un contact, demandé au client à son retour (E4).
enum IssueContact { inconnue, joint, nonJoint }
