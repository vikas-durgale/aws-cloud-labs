# TF-05 · Modules: refactor the VPC into a reusable module

This is a docs-only lab folder. The code lives in [`modules/vpc`](../../modules/vpc) (the module) and [`networking/01-vpc`](../../networking/01-vpc) (the root config that calls it).

## Goal

Move the NET-01 VPC (21 resources) into a reusable module **without changing any real infrastructure**, and prove it with the plan.

## What changed

| Before (NET-01) | After (TF-05) |
|---|---|
| All resources in `networking/01-vpc` | Resources in `modules/vpc`; root holds backend, provider, `module "vpc"`, `moved.tf` and re-exported outputs |
| Resource names like `aws_vpc.lab` | Module convention `aws_vpc.this` (the two routes keep `public` / `private_app`) |
| Inputs `project`, `lab`, `environment`, `aws_region` | Module takes `name_prefix` and `tags`; naming and region stay in the root |
| NAT placed in a hardcoded `public-a` key | NAT placed in the first public subnet by sorted key |
| Root output `subnet_ids` (map by name) | `public_subnet_ids`, `app_subnet_ids`, `db_subnet_ids` (lists by tier) |

## How the move works

Terraform tracks resources by **address**, not by what they are. Moving `aws_vpc.lab` to `module.vpc.aws_vpc.this` without help looks like "delete one, create another".

`moved.tf` has **9 blocks, one per resource block**. A `moved` block without an index moves every `for_each` instance, so 9 blocks cover all 21 instances (6 + 3 + 6 + 1 + 1 + 1 + 1 + 1 + 1). Each block also renames, for example:

```hcl
moved {
  from = aws_vpc.lab
  to   = module.vpc.aws_vpc.this
}
```

## Test procedure

State was empty after NET-01, and a refactor plan against empty state shows "21 to add" whether the `moved` blocks are right or wrong. So the old code was applied just before the test, and destroyed straight after it:

1. Write and review the module on `feat/tf-05-vpc-module`, then commit.
2. `git switch main`, plan to a file, apply: 21 added.
3. `git switch feat/tf-05-vpc-module`, `terraform init -backend-config=backend.hcl` (new module source).
4. Plan to a file, check it, apply it (state-only change), then `terraform destroy`.

## Results

| Check | Predicted | Actual |
|---|---|---|
| Refactor plan | 0 to add, 0 to change, 0 to destroy | ✅ same |
| `grep -c "has moved to"` | 21 (one per instance) | ✅ 21 |
| Output changes | `- subnet_ids`, `+` three tier lists | ✅ same; subnet IDs matched one for one |
| Apply of the refactor plan | no API calls, state only | ✅ 0 added, 0 changed, 0 destroyed |
| Destroy | 21 | ✅ 21 destroyed |

## Design decisions

- **Module location:** `modules/vpc` at the repo root so PRJ-1 and later labs can reuse it.
- **Refactor only:** per-AZ NAT is deferred to TF-06. Mixing a structural change with a behaviour change would make the 0/0/0 proof meaningless.
- **Validation in the module:** tier list defined once (`keys(local.route_tables)`), and at least one public subnet required.
- **Versions:** the module uses a `>=` constraint; the root pins the exact provider version with the lock file.
- **Local source for now:** NET-01 uses `../../modules/vpc`. PRJ-1 (separate repo) will use a Git source pinned to a tag.

## Lessons learned

- A rename is not "just a code change". Without a `moved` block, Terraform plans destroy and create.
- A missed `moved` block cascades. If only the VPC is missed, the subnets, route tables, NAT, routes and associations are replaced too (20 add / 1 change / 20 destroy); the IGW alone updates in place.
- "Moved" does not mean "safe". A moved resource can still be replaced in the same plan, so read each resource line, not only the summary.
- `moved` blocks only change state when the plan is **applied**.
- A refactor can only be proven against real state. Against empty state every plan looks the same.
- One NAT for several AZs works without errors but adds cross-AZ data-transfer cost and makes one AZ a single point of failure.
- A module must not hardcode keys chosen by the caller (the first version used `aws_subnet.this["public-a"]`).
- Plan the module interface (inputs, outputs, root vs module split) before writing code, and version shared modules early.
