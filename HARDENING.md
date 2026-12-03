<!-- markdownlint-disable -->

# Hardening Report: CodelyTV--pr-size-labeler/v1.12.0

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **CodelyTV--pr-size-labeler/v1.12.0** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

The Docker action runs from a Dockerfile with an exec-form ENTRYPOINT ["/entrypoint.sh"]. The runs.args list is not shell-parsed and contains workflow-controlled inputs such as inputs.message_if_xl, inputs.files_to_ignore and the label inputs. entrypoint.sh passes these arguments to main(). In src/main.sh, main() puts them through docpars and runs the generated shell code with eval: `eval "$(/root/bin/docpars -h "$(grep "^##?" "$PR_SIZE_LABELER_HOME/src/main.sh" | cut -c 5-)" : "$@")"`. Values built from input arguments are therefore evaluated as shell code. entrypoint.sh only strips single quotes and newlines first, and that is not a reliable defence against shell metacharacters in the evaluated output.

Locations:

- `src/main.sh:14`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

Replaced the `eval "$(docpars ...)"` line in src/main.sh with a plain bash parser. It reads each --key=value (or --key value) argument, accepts only the 16 option names in the usage text, and sets each variable with `printf -v`, so nothing in an argument is ever run as shell code. An unknown option or a bare word stops the script with an error. That is roughly what docpars did for options outside the usage text. action.yml runs.args and entrypoint.sh are unchanged, so arguments reach main() exactly as before. Not tested: I didn't build or run the container. The docpars binary is still downloaded in the Dockerfile but nothing calls it now.

