# Jenner compatibility bundles

This folder was added by a pull request from the
[Jenner](https://jenneranalytics.com) project. Each `tNNN_*` subdirectory
is a small, self-contained SAS bundle generated from code in this
repository, plus a runner that submits it to the Jenner SAS API so you
can confirm it runs.

## What's in here

```
jenner-check/
├── README.md             # this file
├── run_jenner.sh         # runner for macOS / Linux
├── run_jenner.bat        # runner for Windows
├── run_jenner.sas        # runner you can submit from a SAS session
└── tNNN_<name>/
    ├── script.sas        # the SAS under test (adapted from this repo)
    ├── autoexec.sas      # sets up a small sample dataset + options
    ├── expected.json     # the stable fields a passing run produces
    ├── expected/         # a captured snapshot: log.txt, output.txt, files.md
    └── meta.json         # which source file the bundle came from
```

Each bundle ships a tiny sample dataset shaped like the extrusion
workbook the original script reads, so every step runs on its own
without the source `.xlsm`.

## How to run it

From inside `jenner-check/`:

```bash
./run_jenner.sh --all          # run every bundle
./run_jenner.sh t001_glm_anova_lsmeans   # run just one
```

On Windows, use `run_jenner.bat <bundle>`. The runner concatenates each
bundle's `autoexec.sas` and `script.sas`, submits them to the Jenner API,
and prints the status, log, and any output for a quick look.

You can also paste any of the `script.sas` files (with their
`autoexec.sas` on top) straight into the hosted workspace at
[jenneranalytics.com](https://jenneranalytics.com).

## Don't want future PRs like this?

Reply anywhere on this PR with `no-more-prs` (case-insensitive), or open
an issue titled `jenner-check: opt out`, and we'll stop.
