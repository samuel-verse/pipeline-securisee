# Pipeline CI/CD sécurisée

![déploiement](https://github.com/samuel-verse/pipeline-securisee/actions/workflows/deploiement.yml/badge.svg?branch=int)

Projet d'apprentissage : une pipeline GitHub Actions qui contrôle chaque modification avant de l'accepter. Elle ne traite que les fichiers modifiés (le delta), pas tout le projet.

## Le trajet d'une modification

```text
Pull request ──► secrets ──► verifier ──► merge dans int ──► livrer
                 gitleaks    delta +                         déploiement
                             validation                      simulé
```

Si un contrôle échoue, le merge est bloqué.

## Les fichiers

| Fichier | Rôle |
|---|---|
| `validation.yml` | Se lance sur une pull request vers `int` |
| `deploiement.yml` | Se lance après le merge dans `int` |
| `moteur.yml` | Logique commune : calcule le delta, puis valide ou déploie |
| `scripts/faux-sf.sh` | Faux serveur qui accepte ou refuse le delta |

## Pourquoi ces choix

- **Un workflow réutilisable** : la logique est écrite une seule fois, pour la validation et le déploiement.
- **Deux calculs du delta** : `origin/int..HEAD` sur une pull request, pour voir tout ce qu'elle apporte. `HEAD^..HEAD` après le merge, pour voir ce qu'il vient de changer.
- **Merge commit uniquement** : avec un rebase, `HEAD^..HEAD` ne verrait que le dernier commit.
- **Tout l'historique pour gitleaks** : une clé supprimée du code reste lisible dans les anciens commits.

## Sécurité

- **gitleaks** cherche des clés et des mots de passe à chaque pull request.
- **Branche `int` protégée** : pull request et contrôles verts obligatoires, push direct refusé.
- **Dependabot** vérifie chaque semaine les versions des actions GitHub.

## Tester un échec

Écrire `ERREUR` dans un fichier de `src/`, puis ouvrir une pull request vers `int` : la validation échoue et le merge est bloqué.

## Limites

- La validation interroge un faux serveur et le déploiement affiche seulement un message : rien n'est installé.
- Les fichiers supprimés sont exclus du delta et devraient être traités à part.
- gitleaks passe après le push : il faudrait aussi le lancer avant chaque commit.