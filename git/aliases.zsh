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

# git wtd <branch>: remove the worktree that has <branch> checked out, then delete the branch.
# Shell function so it can step out of the worktree first if the shell is inside it.
_git_wtd () {
  if [ $# -ne 1 ]; then
    echo "usage: git wtd <branch>" >&2
    return 2
  fi
  local dir main
  dir=$(command git worktree list --porcelain | awk -v b="refs/heads/$1" '
    /^worktree / { p = $2 }
    $0 == "branch " b { print p; exit }
  ')
  if [ -z "$dir" ]; then
    echo "git wtd: no worktree for branch '$1'" >&2
    return 1
  fi
  main=$(command git worktree list --porcelain | awk '/^worktree / { print $2; exit }')
  if [ "$dir" = "$main" ]; then
    echo "git wtd: '$1' is checked out in the main worktree" >&2
    return 1
  fi
  case "$PWD/" in
    "$dir"/*) cd "$main" || return ;;
  esac
  command git worktree remove "$dir" && command git branch -D "$1"
}

g () {
  if [ $# -eq 0 ]; then
    command git status -sb
  elif [ "$1" = "cow" ]; then
    shift
    _git_cow "$@"
  elif [ "$1" = "wtd" ]; then
    shift
    _git_wtd "$@"
  else
    command git "$@"
  fi
}
compdef g=git

git () {
  if [ "$1" = "cow" ]; then
    shift
    _git_cow "$@"
  elif [ "$1" = "wtd" ]; then
    shift
    _git_wtd "$@"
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
