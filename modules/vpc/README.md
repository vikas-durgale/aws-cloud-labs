# modules/vpc

Reusable VPC module: one VPC with public, private-app and private-db subnets, an Internet Gateway, one NAT Gateway and tier-based routing.

Used by: [`networking/01-vpc`](../../networking/01-vpc) (local path). Lab write-up: [`terraform/05-modules`](../../terraform/05-modules).

## Usage

```hcl
module "vpc" {
  source = "../../modules/vpc"

  name_prefix    = local.name_prefix
  tags           = local.common_tags
  vpc_cidr_block = "10.20.0.0/20"

  subnets = {
    public-a      = { cidr = "10.20.0.0/24", availability_zone = "ap-southeast-1a", tier = "public" }
    public-b      = { cidr = "10.20.1.0/24", availability_zone = "ap-southeast-1b", tier = "public" }
    private-app-a = { cidr = "10.20.4.0/24", availability_zone = "ap-southeast-1a", tier = "app" }
    private-app-b = { cidr = "10.20.5.0/24", availability_zone = "ap-southeast-1b", tier = "app" }
    private-db-a  = { cidr = "10.20.8.0/24", availability_zone = "ap-southeast-1a", tier = "db" }
    private-db-b  = { cidr = "10.20.9.0/24", availability_zone = "ap-southeast-1b", tier = "db" }
  }
}
```

From another repo, pin a tag instead of a local path:

```hcl
source = "git::https://github.com/vikas-durgale/aws-cloud-labs.git//modules/vpc?ref=vpc-v1.0.0"
```

## Inputs

| Name | Type | Default | Description |
|---|---|---|---|
| `name_prefix` | `string` | — | Prefix for every `Name` tag. The caller owns the naming convention. |
| `tags` | `map(string)` | `{}` | Tags merged into every resource. |
| `vpc_cidr_block` | `string` | — | VPC CIDR. |
| `subnets` | `map(object({ cidr, availability_zone, tier }))` | — | One entry per subnet. The map key is used in the subnet's `Name` tag. |

Validation on `subnets`:
- `tier` must be one of the route-table keys (`public`, `app`, `db`). The list is defined once, in `locals.tf`.
- At least one `public` subnet is required (the NAT Gateway lives there).

## Outputs

| Name | Description |
|---|---|
| `vpc_id` | VPC ID |
| `public_subnet_ids` | Public subnet IDs (ALB) |
| `app_subnet_ids` | Private-app subnet IDs (ASG / EC2) |
| `db_subnet_ids` | Private-db subnet IDs (RDS subnet group) |

Subnet lists are built by filtering on `tier`, so adding an AZ needs no module change.

## Routing

| Tier | Route table | Default route |
|---|---|---|
| public | `<prefix>-public-rt` | `0.0.0.0/0` → Internet Gateway |
| app | `<prefix>-private-app-rt` | `0.0.0.0/0` → NAT Gateway |
| db | `<prefix>-private-db-rt` | none (local only) |

## Limitations

- **One NAT Gateway**, placed in the first public subnet by sorted key. App traffic from other AZs crosses AZ boundaries (data-transfer cost) and loses outbound access if that AZ fails. Per-AZ NAT is planned for TF-06.
- The module declares `required_providers` with a minimum version (`>= 5.0`) only; callers pin exact versions.
