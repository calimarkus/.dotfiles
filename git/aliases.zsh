# git cow <branch>: cd into the worktree that has <branch> checked out.
# A shell function, not a git alias — git subcommands can't chdir the parent shell.
_git_cow () {
  if [ $# -ne 1 ]; then
    echo "usage: git cow <branch>" >&2
    return 2
  fi
  local dir
  dir=$(command git worktree list --porcelain | awk -v b="refs/heads/$1" '
    /^worktree / { p = $2 }
    $0 == "branch " b { print p; exit }
  ')
  if [ -z "$dir" ]; then
    echo "git cow: no worktree for branch '$1'" >&2
    return 1
  fi
  cd "$dir"
}

g () {
  if [ $# -eq 0 ]; then
    command git status -sb
  elif [ "$1" = "cow" ]; then
    shift
    _git_cow "$@"
  else
    command git "$@"
  fi
}
compdef g=git

git () {
  if [ "$1" = "cow" ]; then
    shift
    _git_cow "$@"
  else
    command git "$@"
  fi
}

alias gl='git log --oneline --graph --branches'
compdef _git gl=git-log

alias gl2='git log --oneline --graph --all'
compdef _git gl2=git-log

alias glo='git log --oneline --graph'
compdef _git glo=git-log

alias gs='git status'
compdef _git gs=git-status

alias gb='git branch -l'
compdef _git gb=git-branch

compdef g drop=git checkout --
