# codetective-action

GitHub Action for [codetective](https://github.com/Eng-Elias/codetective): deterministic pull-request scanning with one sticky PR report, SARIF code-scanning upload, inline annotation fallback, and severity-threshold gating.

## Quick start

```yaml
name: codetective

on:
  pull_request:

permissions:
  contents: read
  pull-requests: write
  security-events: write
  statuses: write

concurrency:
  group: codetective-pr-${{ github.event.pull_request.number }}
  cancel-in-progress: true

jobs:
  scan:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
        with:
          fetch-depth: 0

      - uses: Eng-Elias/codetective-action@v1
        with:
          fail_on: high
          check_name: codetective
```

For a clean run, the action exits successfully. Findings at or above `fail_on` make the step fail and, when `check_name` is configured, publish a failing commit status suitable for branch protection.

## Inputs

| Input | Default | Description |
|---|---:|---|
| `token` | `${{ github.token }}` | GitHub token used for PR comments, statuses, annotations, and SARIF upload |
| `version` | `v0.3.2` | codetective release version to install |
| `scanners` | empty | Comma-separated scanner selection; empty means all enabled scanners |
| `fail_on` | `high` | Severity threshold that makes the scan exit 1 (`critical`, `high`, `medium`, `low`, `info`, `never`) |
| `base` | PR base SHA | Base ref/SHA for diff-scoped scans |
| `head` | PR head SHA | Head ref/SHA for diff-scoped scans |
| `format` | `markdown` | Report format written to `report_path` (`markdown`, `json`, or `sarif`) |
| `publish` | `true` | Publish the sticky PR comment on pull requests |
| `annotations` | empty | Override batched inline review comments (`true`/`false`); empty uses config/default |
| `sarif_upload` | empty | Override SARIF upload (`auto`/`never`/`always`); empty uses config/default |
| `check_name` | empty | Publish a commit status with this context; empty disables commit statuses |
| `full_scan` | `false` | Scan the full repository instead of diff-scoping to the pull request |
| `path` | `.` | Repository path to scan |

## Outputs

| Output | Description |
|---|---|
| `findings_count` | Number of normalized findings |
| `sarif_path` | Path to the normalized SARIF report |
| `exit_code` | codetective process exit code |
| `report_path` | Path to the report in the requested format |

Because a threshold-failing scan exits nonzero, read outputs in later steps with `if: always()` and `steps.<id>.outputs.<name>`.

## Permissions and forked pull requests

- `contents: read` — checkout and diff metadata
- `pull-requests: write` — sticky comment and fallback review annotations
- `security-events: write` — optional SARIF code-scanning upload
- `statuses: write` — optional commit status when `check_name` is set

Forked pull requests often receive read-only tokens. codetective still scans and gates; publishing operations degrade to warnings rather than hiding the scan result.

## Configuration

The action respects a repository-root `codetective.yaml` when present. See the [configuration reference](https://github.com/Eng-Elias/codetective/blob/v0.3.2/docs/CONFIG.md) and [CI guide](https://github.com/Eng-Elias/codetective/blob/v0.3.2/docs/CI.md).

## Pinning

For maximum immutability, pin to a full commit SHA. The `v1` major tag is provided for convenient stable updates within the v1 action interface. The codetective binary and scanner binaries installed by the action are pinned and checksum-verified.

## License

Creative Commons Attribution-NonCommercial-ShareAlike 4.0 International. See [LICENSE](LICENSE).
