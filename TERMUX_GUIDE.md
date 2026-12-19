# Termux Guide — Référence rapide (Redmi 13C)

## 1. Démarrage après fermeture complète
cd ~/projects && source .venv/bin/activate
echo "VENV=${VIRTUAL_ENV:-absent}"
git pull --rebase && git status -s && git log -n 3 --oneline

## 2. Boucle de développement & tests
python -m py_compile src/api_fetcher.py
PYTHONPATH=. python -m unittest tests/test_api_fetcher.py -v
python -m src.api_fetcher

## 3. Git (minuscules obligatoires)
git status -s          # M = modifié, A = ajouté, ?? = non suivi, D = supprimé
git diff               # vérifier les lignes modifiées
git add -A && git commit -m "feat: ..." && git push

## 4. Raccourcis ~/.bashrc (à ajouter une seule fois)
# alias pdev='cd ~/projects && ([ -f .venv/bin/activate ] && source .venv/bin/activate; git status -s && git log -n 3 --oneline)'
# alias ut='cd ~/projects && PYTHONPATH=. python -m unittest tests/test_api_fetcher.py -v'

## 5. Limites réelles Android / Termux vs solutions
- Stockage : garder le code dans ~/projects ; éviter les builds lourds sur /sdcard.
- Réseau / SSH : utiliser Ed25519 (git@github.com:Wil23700/projets.git).
- Arrière-plan : Android peut suspendre Termux -> désactiver optimisation batterie + tmux + termux-wake-lock.
- Python : .venv isolé ; si une roue C échoue -> déporter vers PC/VPS ou CI (GitHub Actions).
- Droits système : pas de contournement total des sandboxes Android sans root.
