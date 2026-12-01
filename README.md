# oci-budget-guardrails

Out-of-the-box cost guardrails on Oracle Cloud Infrastructure using only built-in
services: an OCI **Budget** with actual-spend and forecast alert rules, a
**Notifications (ONS)** topic with an email subscription, and an **Events** rule
that routes budget-alert events to a small Python notifier **Function**. All
expressed as tested Terraform modules plus unit-tested function code.

## Deployment status (read this first)

**Nothing in this repo has been applied to a live OCI tenancy.** What has actually
run, in CI and locally:

- `terraform fmt -check`, `terraform init -backend=false`, `terraform validate` against the real OCI provider schema
- `terraform test` with a **mocked** OCI provider (5 runs, offline, no cloud calls)
- Python unit tests for the notifier handler (offline, no cloud calls)

It has **not** been deployed, and no screenshots here show a live OCI console
session. The Terraform is written to be apply-ready for a real tenancy (variables,
no hard-coded OCIDs), but applying it would create real resources and needs the
owner's approval and credentials first.

## Architecture (all built-in OCI services)

```
OCI Budget (actual + forecast alert rules)
        │  emits com.oraclecloud.budgets.createalertruletrigger
        ▼
OCI Events rule  ──► OCI Functions notifier (Python)  ──► ONS topic ──► email subscription
```

- `terraform/modules/notifications` - ONS topic + email subscription
- `terraform/modules/budget` - Budget on a compartment with two alert rules
  (actual spend >= threshold %, forecast spend >= threshold %)
- `terraform/modules/events` - Events rule matching budget alert-rule triggers,
  action targeting the notifier function
- `terraform/environments/dev` - composition root wiring the three modules with a
  placeholder notifier function OCID (variable, never committed real)
- `fn/notify/handler.py` - dependency-free notifier: validates the budget event,
  computes severity, formats the notification message

## What is real vs simulated

| Piece | Status |
| --- | --- |
| Terraform modules, environment, CI workflow | Real code, validated and tested offline |
| `terraform test` results | Real runs against a mocked provider |
| Python notifier + tests | Real code, real executed tests |
| Any live OCI budget, topic, rule or function | **Not created** - requires tenancy + approval |

## Local checks

```
terraform -chdir=terraform/environments/dev init -backend=false
terraform -chdir=terraform/environments/dev validate
terraform -chdir=terraform/environments/dev test
python -m unittest discover -s tests -v
```

CI runs the same four commands on every push (see `.github/workflows/ci.yml`).
