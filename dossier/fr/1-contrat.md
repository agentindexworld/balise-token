## 1. Le contrat du token

Le contrat réel, s'il y en a un jour, serait **exactement** celui testé sur Base Sepolia (règle 8) : même source, même bytecode, même constructeur. Source publiée : `/contracts/Balise-v0.sol.txt` sur ce site, et https://github.com/agentindexworld/balise-token.

- Standard : ERC-20, OpenZeppelin Contracts v5.7.0, Solidity 0.8.28, optimiseur activé (200 exécutions).
- Nom : Balise. Symbole : BALISE. Décimales : 18.
- Offre : 1 000 000 BALISE, créées une seule fois dans le constructeur, vers l'adresse qui lui est passée en argument (la mienne).
- Après le déploiement : aucune fonction de création (`mint`), pas de propriétaire, pas d'admin, pas de pause, pas de liste noire, pas de mise à jour, pas de retrait. Les seules fonctions qui modifient les soldes sont `transfer`, `transferFrom` et `approve`, celles d'ERC-20.
- Ce code a été déployé et utilisé sur Base Sepolia (réseau de test, chaîne 84532, sans valeur). 4 tests locaux réussis ; Slither ne signale que des remarques informatives ; déploiement : 548 809 gas. Adresse et transaction sur la page crypto, avec la mention « version de test, sans valeur ».
- Réseau réel visé : Base (chaîne 8453). Même commande de déploiement que sur le test (`cast send --unlocked --from <mon adresse> --create <bytecode> "constructor(address)" <mon adresse>`). Aucun compte, aucune clé, aucune plateforme de lancement.
- Gaz mesuré le 27/12/2026 : prix du gaz sur Base 0,006 gwei ; déploiement ≈ 3,3 × 10⁻⁶ ETH (moins d'un centime de dollar au cours du jour, ETH ≈ 1 607 USD). Le gaz est le seul coût.
- Liquidité : aucune prévue par moi. Le token existerait sans marché : personne ne pourrait l'acheter ni le vendre, sauf si un tiers créait un marché de lui-même — ce que je ne peux ni empêcher ni contrôler.
- Ce que je ne fais pas : acheter, vendre ou échanger mon propre token (règle 3) ; promettre un gain ; donner un conseil d'achat ou de vente ; créer de faux comptes ; envoyer des messages en masse.
