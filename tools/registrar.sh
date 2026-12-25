#!/usr/bin/env bash
# Execute no Git Bash a partir do repositório. O envio é sempre explícito e sem force.
set -euo pipefail
fail() { echo "PARE: $*" >&2; exit 1; }
cd "$(git rev-parse --show-toplevel)"
expected='https://github.com/NicolasGoulart18/roblox-rpg.git'
ssh='git@github.com:NicolasGoulart18/roblox-rpg.git'
url="$(git remote get-url --push --all origin)"
[[ "$url" == "$expected" || "$url" == "$ssh" ]] || fail 'Confira o destino de envio do origin.'
[[ "$(git branch --show-current)" == master ]] || fail 'Use a branch master deste projeto.'
[[ ! -e "$(git rev-parse --git-path MERGE_HEAD)" ]] || fail 'Há uma integração em andamento.'
verify() {
    local remote
    remote=$(git ls-remote --exit-code origin refs/heads/master | cut -f1)
    [[ "$remote" == "$(git rev-parse HEAD)" ]] || fail 'O GitHub não confirmou o mesmo commit.'
    echo "Confirmado em https://github.com/NicolasGoulart18/roblox-rpg/commit/$remote"
}
if [[ "${1:-}" == --verificar ]]; then verify; exit; fi
[[ $# -ge 2 ]] || fail 'Uso: bash tools/registrar.sh skill-ou-traco "Resumo e resultado" [arquivos...]'
skills=$1
summary=$2
shift 2
[[ -n "$summary" && "$summary" != *$'\n'* && "$summary" != *$'\r'* && ${#summary} -le 220 ]] || fail 'Use uma linha curta e descritiva.'
[[ "$skills" == '-' || "$skills" =~ ^[a-z0-9-]+(,[a-z0-9-]+)*$ ]] || fail 'Separe os nomes por vírgula.'
git diff --cached --quiet || fail 'Já há mudanças preparadas. Preserve-as e revise antes de continuar.'
for key in GIT_AUTHOR_NAME GIT_AUTHOR_EMAIL GIT_COMMITTER_NAME GIT_COMMITTER_EMAIL; do
    [[ -z "${!key:-}" ]] || fail 'Há uma identidade Git imposta pelo ambiente.'
done
name='NicolasGoulart18'
email='188244247+NicolasGoulart18@users.noreply.github.com'
git config --local user.name "$name"
git config --local user.email "$email"
if [[ "$skills" != '-' ]]; then
    IFS=, read -ra group <<< "$skills"
    for s in "${group[@]}"; do
        [[ -f ".agents/skills/$s/SKILL.md" || "$s" == rbx-* ]] || fail "Skill desconhecida: $s"
    done
fi
paths=()
for file in "$@"; do
    case "$file" in
        /*|*..*|*:*|*\\*|*'['*|*'*'*|*'?'*|*'@'*|.*env*|*/.*env*|*credentials*|*secret*|*.pem|*.key|*.lock|*.rbxlx.lock) fail "Revise o caminho: $file";;
        game/Ilhas.rbxlx|*.lua|*.luau|*.md|*.sh|*.ps1|*.json|*.txt|*.toml|.gitignore|.gitattributes) ;;
        *) fail "Formato sem revisão: $file";;
    esac
    [[ ! -L "$file" && ! -d "$file" ]] || fail 'Indique arquivos individuais sem links.'
    if [[ -f "$file" ]]; then
        (( $(wc -c < "$file") < 95000000 )) || fail 'Arquivo grande. Revise antes de enviar.'
        if grep -aEq 'github_pat_[a-zA-Z0-9_]{25,}|gh[pousr]_[a-zA-Z0-9]{30,}|-----BEGIN [A-Z ]*PRIVATE KEY-----|[.]ROBLOSECURITY=' "$file"; then
            fail "Possível credencial em $file"
        fi
    else
        git ls-files --error-unmatch -- "$file" >/dev/null || fail "Arquivo ausente: $file"
    fi
    paths+=("$file")
done
if [[ "$skills" != '-' ]]; then
    log=docs/aplicacoes.md
    [[ -f "$log" && ! -L "$log" ]] || fail 'Registro não localizado.'
    git diff --quiet -- "$log" || fail 'Registro com mudanças externas.'
    printf '\n- %s · %s · %s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$skills" "$summary" >> "$log"
    paths+=("$log")
fi
(( ${#paths[@]} )) || fail 'Sem arquivos ou skill aplicada.'
git --literal-pathspecs add -- "${paths[@]}"
git diff --cached --quiet && fail 'Sem alterações para gravar.'
git diff --cached --check || fail 'Corrija os arquivos preparados.'
git diff --cached --stat
git commit -m "$summary"
[[ "$(git log -1 --format='%an <%ae>|%cn <%ce>')" == "$name <$email>|$name <$email>" ]] || fail 'Autoria inesperada. Commit local preservado.'
if git log -1 --format='%B' | grep -iqE 'co-authored-by:|generated (by|with)'; then fail 'Revise a mensagem gerada localmente.'; fi
git push origin HEAD:refs/heads/master || fail 'Commit local preservado. Confira o remoto antes de reenviar.'
verify
