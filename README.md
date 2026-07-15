# Crash Reproduction Harness

A minimal, self-contained reproduction of a real crash class and its fix.

## The bug

`parse_percent.sh` converts a "used/total" ratio string (e.g. `40/50`) into a
percentage. The original implementation crashed with a division-by-zero when
`total` was `0`, and aborted on malformed input (missing the `/` separator).

Under `set -e` these edge cases abort the whole script — the "crash" we want to
reproduce.

## Reproduce

```sh
./repro.sh
```

`repro.sh` runs three cases against the BUGGY implementation:

1. valid input     -> exits 0, prints the percentage
2. divide-by-zero  -> aborts (crash reproduced)
3. malformed input -> aborts (crash reproduced)

The FIXED code (`parse_percent.sh`) handles all three gracefully.

## Test

```sh
./test_repro.sh
```

Exits 0 when the fix behaves correctly and the buggy version still crashes as
documented.
