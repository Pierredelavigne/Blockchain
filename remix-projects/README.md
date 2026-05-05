# Exercices Solidity — Remix Projects

Quatre contrats progressifs pour maîtriser les bases de Solidity : état, accès, ETH, et tokens ERC-20.

---

## Exercice 1 — `Counter.sol`

Un compteur on-chain avec contrôle d'accès basique.

**Ce que ça fait :**
- N'importe qui peut appeler `increment()` pour augmenter le compteur de 1.
- Seul le déployeur (`owner`) peut `decrement()` ou `reset()`.
- Si on essaie de décrémenter à zéro, le contrat revert.
- Chaque modification émet un event `Counted(address, uint256)`.

**Concepts clés :** `immutable`, `modifier`, `event`, `require`.

**Bonus implémenté :**
- `incrementBy(n)` : incrémente de n, revert si `n > 100`.
- Anti-spam : `increment()` ne peut être appelé qu'une fois par bloc et par adresse (via un mapping `address => uint256`).

---

## Exercice 2 — `Whitelist.sol`

Un registre d'adresses autorisées géré par un admin.

**Ce que ça fait :**
- L'admin peut ajouter (`addToWhitelist`) ou retirer (`removeFromWhitelist`) des adresses une par une.
- `addBatch` permet d'en ajouter plusieurs d'un coup — les doublons sont silencieusement ignorés.
- Toute tentative d'appel par un non-admin lève une **custom error** `NotAdmin(address caller)` (plus efficace en gas qu'un `require` avec string).
- Un compteur `whitelistedCount` suit le nombre d'adresses actives.

**Concepts clés :** `mapping`, `custom error`, modifier, `calldata`.

**Bonus implémenté :**
- `transferAdmin(newAdmin)` : l'admin peut céder son rôle (incompatible avec `immutable`, donc `admin` est une variable de storage).
- Délai 24h : chaque adresse ajoutée a un `activeFrom = block.timestamp + 24h`. La fonction `isActive(address)` retourne `true` seulement une fois ce délai écoulé.

---

## Exercice 3 — `PaymentSplitter.sol`

Un contrat qui répartit les ETH reçus entre plusieurs bénéficiaires selon des parts proportionnelles.

**Ce que ça fait :**
- Au déploiement, on définit une liste de payees et leurs parts (ex: Alice=50, Bob=30, Carol=20).
- Le contrat accepte des ETH via `receive()` et accumule le total dans `totalReceived`.
- `pendingPayment(account)` calcule ce qu'une adresse peut retirer : `(totalReceived × shares / totalShares) - déjà retiré`.
- `release(account)` transfère le montant disponible vers l'adresse, puis met à jour `released[account]`.

**Pattern utilisé : pull-payment** — les bénéficiaires retirent eux-mêmes leurs fonds plutôt que le contrat les pousse. Cela évite les attaques par reentrancy et les blocages si un destinataire rejette les ETH.

**Concepts clés :** `receive()`, `mapping`, `.call{value}`, arithmétique de parts.

**Bonus implémenté :**
- `addPayee(address, shares)` : l'admin peut ajouter un nouveau bénéficiaire après déploiement.

---

## Exercice 4 — `VotingToken.sol`

Un token ERC-20 dont les détenteurs peuvent voter sur des propositions, avec un poids de vote proportionnel à leur solde.

**Ce que ça fait :**
- Déploie un ERC-20 standard ("Voting Token" / VOTE) et minte 1 000 000 VOTE au déployeur.
- N'importe quel détenteur d'au moins 1 VOTE peut créer une proposition via `createProposal(description)`.
- `vote(proposalId)` enregistre le vote : le poids = `balanceOf(msg.sender)` au moment de l'appel. On ne peut voter qu'une fois par proposition.
- `topProposal()` parcourt toutes les propositions et retourne l'id et le score de celle qui a le plus de votes.

**Concepts clés :** héritage OpenZeppelin (`ERC20`), `struct`, tableau dynamique, `mapping` imbriqué.

**Limite connue :** le poids de vote se base sur le solde au moment du vote, pas à la création de la proposition. Un attaquant peut acheter des tokens, voter, puis les revendre. Le bonus ERC20Votes (snapshot) corrige ça.

**Bonus implémenté :**
- `createProposalWithDeadline(description, deadline)` : crée une proposition avec une date d'expiration. Après la deadline, `vote()` revert avec `ProposalExpired`.

---

## Lancer les contrats dans Remix

1. Ouvrir [remix.ethereum.org](https://remix.ethereum.org) et charger ce dossier via **File Explorer > Open Folder**.
2. Sélectionner le contrat voulu dans `contracts/`.
3. Compiler avec le compilateur **0.8.20+**.
4. Déployer sur **Remix VM (Shanghai)** pour tester localement.
5. Pour `VotingToken.sol`, Remix télécharge automatiquement OpenZeppelin à la compilation.
