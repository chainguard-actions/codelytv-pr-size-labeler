<!-- markdownlint-disable -->

# Hardening Report: CodelyTV--pr-size-labeler/v1.11.1

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **CodelyTV--pr-size-labeler/v1.11.1** was hardened automatically. 3 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### unsafe-shell (severity: high)

Carried forward from this version's previous harden, which fixed it; fix it again unless the code no longer has the problem. install-dependencies.sh pipes a remotely fetched script directly to bash without first downloading and verifying it. The pattern `curl -fsSL https://bashunit.com/install.sh | bash -s -- lib 0.51.0` executes arbitrary remote content in the runner shell, which is a supply-chain risk if the remote URL is compromised or redirected.

Locations:

- `install-dependencies.sh:5`

### prior-fix (severity: high)

Carried forward from this version's previous harden, which fixed it; fix it again unless the code no longer has the problem. The previous harden changed install-dependencies.sh without recording a finding for it, and this analysis reported nothing there. Re-apply its security changes unless the code no longer needs them. The previous patch:
```diff
diff --git a/install-dependencies.sh b/install-dependencies.sh
index d73ba56..ffa5f0e 100755
--- a/install-dependencies.sh
+++ b/install-dependencies.sh
@@ -2,4 +2,7 @@
 set -euo pipefail
 
 ## bashunit
-curl -fsSL https://bashunit.com/install.sh | bash -s -- lib 0.51.0
+BASHUNIT_INSTALL_SCRIPT="$(mktemp)"
+curl -fsSL https://bashunit.com/install.sh -o "$BASHUNIT_INSTALL_SCRIPT"
+bash "$BASHUNIT_INSTALL_SCRIPT" lib 0.51.0
+rm -f "$BASHUNIT_INSTALL_SCRIPT"

```

Locations:

- `install-dependencies.sh`

### prior-fix (severity: high)

Carried forward from this version's previous harden, which fixed it; fix it again unless the code no longer has the problem. The previous harden changed src/main.sh without recording a finding for it, and this analysis reported nothing there. Re-apply its security changes unless the code no longer needs them. The previous patch:
```diff
diff --git a/src/main.sh b/src/main.sh
index 62e92be..61b1c4b 100644
--- a/src/main.sh
+++ b/src/main.sh
@@ -11,7 +11,31 @@ source "$PR_SIZE_LABELER_HOME/src/misc.sh"
 ##? Usage:
 ##?   main.sh --github_token=<token> --xs_label=<label> --xs_max_size=<size> --s_label=<label> --s_max_size=<size> --m_label=<label> --m_max_size=<size> --l_label=<label> --l_max_size=<size> --xl_label=<label> --fail_if_xl=<false> --message_if_xl=<message> --github_api_url=<url> --files_to_ignore=<files> --ignore_line_deletions=<false> --ignore_file_deletions=<false>
 main() {
-  eval "$(/root/bin/docpars -h "$(grep "^##?" "$PR_SIZE_LABELER_HOME/src/main.sh" | cut -c 5-)" : "$@")"
+  local github_token="" xs_label="" xs_max_size="" s_label="" s_max_size=""
+  local m_label="" m_max_size="" l_label="" l_max_size="" xl_label=""
+  local fail_if_xl="" message_if_xl="" github_api_url="" files_to_ignore=""
+  local ignore_line_deletions="" ignore_file_deletions=""
+
+  for arg in "$@"; do
+    case "$arg" in
+      --github_token=*)       github_token="${arg#--github_token=}" ;;
+      --xs_label=*)           xs_label="${arg#--xs_label=}" ;;
+      --xs_max_size=*)        xs_max_size="${arg#--xs_max_size=}" ;;
+      --s_label=*)            s_label="${arg#--s_label=}" ;;
+      --s_max_size=*)         s_max_size="${arg#--s_max_size=}" ;;
+      --m_label=*)            m_label="${arg#--m_label=}" ;;
+      --m_max_size=*)         m_max_size="${arg#--m_max_size=}" ;;
+      --l_label=*)            l_label="${arg#--l_label=}" ;;
+      --l_max_size=*)         l_max_size="${arg#--l_max_size=}" ;;
+      --xl_label=*)           xl_label="${arg#--xl_label=}" ;;
+      --fail_if_xl=*)         fail_if_xl="${arg#--fail_if_xl=}" ;;
+      --message_if_xl=*)      message_if_xl="${arg#--message_if_xl=}" ;;
+      --github_api_url=*)     github_api_url="${arg#--github_api_url=}" ;;
+      --files_to_ignore=*)    files_to_ignore="${arg#--files_to_ignore=}" ;;
+      --ignore_line_deletions=*)  ignore_line_deletions="${arg#--ignore_line_deletions=}" ;;
+      --ignore_file_deletions=*)  ignore_file_deletions="${arg#--ignore_file_deletions=}" ;;
+    esac
+  done
 
   ensure::env_variable_exist "GITHUB_REPOSITORY"
   ensure::env_variable_exist "GITHUB_EVENT_PATH"

```

Locations:

- `src/main.sh`

## Iteration Notes

### Iteration 1

**Fixes applied:** unsafe-shell, prior-fix

**Notes:**

I re-applied both fixes from the previous harden; nothing has been run yet.

1. install-dependencies.sh: the bashunit installer used to be piped from curl straight into bash. It is now saved to a temp file with mktemp and then run as `bash "$f" lib 0.51.0`. I dropped the `-s --` that only made sense for the piped form, so the script still receives `lib` as its first argument.

2. src/main.sh: the line that `eval`ed docpars output is gone. In its place is a loop that reads each `--name=value` argument and assigns it to a local variable, so the same variables are set without anything being evaluated. The action.yml Docker args already pass every input as `--name=value`, so the call format is unchanged.

The Dockerfile still downloads docpars, but nothing uses it any more.

