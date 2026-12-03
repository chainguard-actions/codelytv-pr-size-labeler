#!/usr/bin/env bash

source "$PR_SIZE_LABELER_HOME/src/ensure.sh"
source "$PR_SIZE_LABELER_HOME/src/github.sh"
source "$PR_SIZE_LABELER_HOME/src/github_actions.sh"
source "$PR_SIZE_LABELER_HOME/src/labeler.sh"
source "$PR_SIZE_LABELER_HOME/src/misc.sh"

##? Adds a size label to a GitHub Pull Request
##?
##? Usage:
##?   main.sh --github_token=<token> --xs_label=<label> --xs_max_size=<size> --s_label=<label> --s_max_size=<size> --m_label=<label> --m_max_size=<size> --l_label=<label> --l_max_size=<size> --xl_label=<label> --fail_if_xl=<false> --message_if_xl=<message> --github_api_url=<url> --files_to_ignore=<files> --ignore_line_deletions=<false> --ignore_file_deletions=<false>
main() {
  # Parse --key=value (or --key value) arguments without evaluating any of
  # their content as shell code (previously docpars output was eval'd).
  local __known_opts=" github_token xs_label xs_max_size s_label s_max_size m_label m_max_size l_label l_max_size xl_label fail_if_xl message_if_xl github_api_url files_to_ignore ignore_line_deletions ignore_file_deletions "
  local __opt __key __value
  for __opt in $__known_opts; do
    printf -v "$__opt" '%s' ""
  done
  while [ $# -gt 0 ]; do
    __opt="$1"
    shift
    case "$__opt" in
      --*=*)
        __key="${__opt%%=*}"
        __key="${__key#--}"
        __value="${__opt#*=}"
        ;;
      --*)
        __key="${__opt#--}"
        if [ $# -gt 0 ]; then
          __value="$1"
          shift
        else
          __value=""
        fi
        ;;
      *)
        echo "Unknown argument: $__opt" >&2
        exit 1
        ;;
    esac
    case "$__known_opts" in
      *" $__key "*)
        printf -v "$__key" '%s' "$__value"
        ;;
      *)
        echo "Unknown option: --$__key" >&2
        exit 1
        ;;
    esac
  done

  ensure::env_variable_exist "GITHUB_REPOSITORY"
  ensure::env_variable_exist "GITHUB_EVENT_PATH"

  export GITHUB_TOKEN="$github_token"
  export GITHUB_API_URL="$github_api_url"

  labeler::label \
    "$xs_label" \
    "$xs_max_size" \
    "$s_label" \
    "$s_max_size" \
    "$m_label" \
    "$m_max_size" \
    "$l_label" \
    "$l_max_size" \
    "$xl_label" \
    "$fail_if_xl" \
    "$message_if_xl" \
    "$files_to_ignore" \
    "$ignore_line_deletions" \
    "$ignore_file_deletions"

  exit $?
}
