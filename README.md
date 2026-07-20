# 🌐 Cloudflare **Load Balancer** Terraform Module

> Manage a Cloudflare **load balancer** — health-aware traffic steering across origin pools — targeting `cloudflare/cloudflare ~> 5.0`.

![Terraform](https://img.shields.io/badge/Terraform-%3E%3D1.12.0-7B42BC?logo=terraform&logoColor=white)
![Provider](https://img.shields.io/badge/cloudflare%2Fcloudflare-~%3E%205.0-F38020?logo=cloudflare&logoColor=white)
![Module Version](https://img.shields.io/badge/module-v1.0.0-1F6FEB)
![Type](https://img.shields.io/badge/type-standalone-8957E5)
![Resources](https://img.shields.io/badge/resources-1-2E7D32)

## 🧩 Overview

This module manages one `cloudflare_load_balancer`:

- 🌐 **Health-aware steering** — a DNS hostname that steers across `default_pools` with a `fallback_pool`.
- 🗺️ **Geo-steering** — optional `country_pools` / `region_pools` / `pop_pools` for locality.
- 🔒 **Proxied by default** — orange-clouded through Cloudflare (WAF/DDoS/TLS) unless you grey-cloud it.

> 💡 **Why it matters:** the load balancer is the zone-scoped front door that ties account-scoped pools together with steering and failover. Proxied-by-default keeps edge protections on unless you opt out.

## ❤️ Support this project

If these Terraform modules have been helpful to you or your organization, I'd appreciate your support
in any of the following ways:

- ⭐ **Star this repository** to help others discover this Terraform module.
- 🤝 **Connect with me on LinkedIn:** [linkedin.com/in/microsoftexpert](https://www.linkedin.com/in/microsoftexpert)
- ☕ **Buy me a coffee:** [buymeacoffee.com/microsoftexpert](https://buymeacoffee.com/microsoftexpert)

Whether it's a star, a professional connection, or a coffee, every gesture helps keep these modules
actively maintained and continually improving. Thank you for being part of the community!

## 🗺️ Where this fits in the family

```mermaid
graph LR
  zone["terraform-cloudflare-zone"]:::sib
  pool["terraform-cloudflare-load-balancer-pool"]:::sib
  lb["terraform-cloudflare-load-balancer (this module)"]:::this
  res["cloudflare_load_balancer"]:::keystone

  zone -->|"zone id"| lb
  pool -->|"pool ids"| lb
  lb -->|"manages"| res

  classDef this fill:#F38020,color:#fff,stroke:#F38020;
  classDef keystone fill:#FBAD41,color:#000,stroke:#FBAD41;
  classDef sib fill:#f5f5f5,color:#333,stroke:#cccccc;
```

## 🧬 What this module builds

```mermaid
graph TD
  zid["zone_id"]:::in
  lb["load_balancer = name, default_pools, fallback_pool, steering"]:::in
  this["cloudflare_load_balancer.this"]:::this
  oid["output: id"]:::out
  onm["output: name"]:::out
  op["output: proxied"]:::out

  zid --> this
  lb --> this
  this --> oid
  this --> onm
  this --> op

  classDef this fill:#F38020,color:#fff,stroke:#F38020;
  classDef in fill:#f5f5f5,color:#333,stroke:#cccccc;
  classDef out fill:#eeeeff,color:#333,stroke:#9999ff;
```

**Resource inventory**

| Resource | Name | Cardinality | Role |
|---|---|---|---|
| `cloudflare_load_balancer` | `this` | 1 (keystone) | A zone-scoped load balancer. |

## ✅ Provider / Versions

| Requirement | Value |
|---|---|
| Terraform | `>= 1.12.0` |
| Provider | `cloudflare/cloudflare ~> 5.0` |
| Provider block | **None** — the caller configures the provider and supplies `CLOUDFLARE_API_TOKEN` out of band. |
| Scope | `zone_id` (per-resource input, not provider config). |

**Schema notes that bite** (verified against the live provider schema):

- ⚠️ **`default_pools` and `fallback_pool` are required** and reference account-scoped pool IDs — cross the zone/account boundary via the pool module's `id` output.
- 🔒 **`proxied` defaults to `true`** here (orange cloud → edge protections). Set `false` for a grey-cloud DNS-only LB.
- ℹ️ **Geo-steering maps** (`country_pools`/`region_pools`/`pop_pools`) map codes to ordered pool-ID lists; `steering_policy` selects which mechanism is used.
- ℹ️ **`rules` is a BETA field** modeled as `any`; the provider validates its structure.
- 🔒 **`session_affinity_attributes.secure = "Always"`** enforces the Secure flag on the affinity cookie.

## 🔑 Required Cloudflare API Token Permissions

- `Load Balancers` · **Read**
- `Load Balancers` · **Write**

## Cloudflare Prerequisites

- The zone exists and its `zone_id` is known, with Load Balancing enabled.
- The origin **pools already exist** (see `terraform-cloudflare-load-balancer-pool`); you reference their ids.

## 📁 Module Structure

```
terraform-cloudflare-load-balancer/
├── providers.tf     # terraform{} + required_providers (cloudflare ~> 5.0); no provider block
├── variables.tf     # zone_id + load_balancer{} — pools required, proxied-by-default, typed steering
├── main.tf          # cloudflare_load_balancer.this
├── outputs.tf       # id first, then zone_id, name, enabled, proxied
├── README.md        # this document
├── SCOPE.md         # cross-module contract
├── LICENSE          # MIT
└── .gitignore       # canonical library ignore set
```

## ⚙️ Quick Start

```hcl
provider "cloudflare" {}
# export CLOUDFLARE_API_TOKEN=... (scoped to Load Balancers)

module "lb" {
  source  = "git::https://github.com/microsoftexpert/terraform-cloudflare-load-balancer.git?ref=v1.0.0"
  zone_id = var.zone_id
  load_balancer = {
    name          = "www.example.com"
    default_pools = [var.primary_pool_id]
    fallback_pool = var.primary_pool_id
  }
}
```

## 🔌 Cross-Module Contract

**Consumes**

| Input | Type | Typical source |
|---|---|---|
| `zone_id` | `string` | `terraform-cloudflare-zone` (`id`) or any zone |
| `load_balancer` | `object({...})` | caller; pool IDs from `terraform-cloudflare-load-balancer-pool` |

**Emits**

| Output | Description | Consumed by |
|---|---|---|
| `id` | Load balancer identifier | audit |
| `zone_id` | Zone scope (echoed) | composition |
| `name` | DNS hostname | DNS / audit |
| `enabled` | Whether it's enabled | posture checks |
| `proxied` | Orange-clouded or not | posture checks |

## 📚 Example Library

<details><summary><strong>1 · Minimal (one pool)</strong></summary>

```hcl
module "lb" {
  source  = "git::https://github.com/microsoftexpert/terraform-cloudflare-load-balancer.git?ref=v1.0.0"
  zone_id = var.zone_id
  load_balancer = { name = "www.example.com", default_pools = [var.pool_id], fallback_pool = var.pool_id }
}
```

</details>

<details><summary><strong>2 · Region-based geo-steering</strong></summary>

```hcl
module "lb" {
  source  = "git::https://github.com/microsoftexpert/terraform-cloudflare-load-balancer.git?ref=v1.0.0"
  zone_id = var.zone_id
  load_balancer = {
    name            = "www.example.com"
    default_pools   = [var.us_pool_id]
    fallback_pool   = var.us_pool_id
    steering_policy = "geo"
    region_pools    = { WNAM = [var.us_pool_id], WEU = [var.eu_pool_id] }
  }
}
```

</details>

<details><summary><strong>3 · Country pools</strong></summary>

```hcl
module "lb" {
  source  = "git::https://github.com/microsoftexpert/terraform-cloudflare-load-balancer.git?ref=v1.0.0"
  zone_id = var.zone_id
  load_balancer = {
    name            = "www.example.com"
    default_pools   = [var.us_pool_id]
    fallback_pool   = var.us_pool_id
    steering_policy = "geo"
    country_pools   = { US = [var.us_pool_id], GB = [var.eu_pool_id] }
  }
}
```

</details>

<details><summary><strong>4 · Random steering with weights</strong></summary>

```hcl
module "lb" {
  source  = "git::https://github.com/microsoftexpert/terraform-cloudflare-load-balancer.git?ref=v1.0.0"
  zone_id = var.zone_id
  load_balancer = {
    name            = "www.example.com"
    default_pools   = [var.pool_a, var.pool_b]
    fallback_pool   = var.pool_a
    steering_policy = "random"
    random_steering = { pool_weights = { (var.pool_a) = 0.8, (var.pool_b) = 0.2 } }
  }
}
```

</details>

<details><summary><strong>5 · Cookie session affinity</strong></summary>

```hcl
module "lb" {
  source  = "git::https://github.com/microsoftexpert/terraform-cloudflare-load-balancer.git?ref=v1.0.0"
  zone_id = var.zone_id
  load_balancer = {
    name                 = "www.example.com"
    default_pools        = [var.pool_id]
    fallback_pool        = var.pool_id
    session_affinity     = "cookie"
    session_affinity_ttl = 1800
  }
}
```

</details>

<details><summary><strong>6 · Secure affinity cookie</strong></summary>

```hcl
module "lb" {
  source  = "git::https://github.com/microsoftexpert/terraform-cloudflare-load-balancer.git?ref=v1.0.0"
  zone_id = var.zone_id
  load_balancer = {
    name             = "www.example.com"
    default_pools    = [var.pool_id]
    fallback_pool    = var.pool_id
    session_affinity = "cookie"
    session_affinity_attributes = { secure = "Always", samesite = "Strict" }
  }
}
```

> 🔒 `secure = "Always"` forces the Secure flag on the affinity cookie.
</details>

<details><summary><strong>7 · Adaptive routing (failover across pools)</strong></summary>

```hcl
module "lb" {
  source  = "git::https://github.com/microsoftexpert/terraform-cloudflare-load-balancer.git?ref=v1.0.0"
  zone_id = var.zone_id
  load_balancer = {
    name             = "www.example.com"
    default_pools    = [var.pool_a, var.pool_b]
    fallback_pool    = var.pool_a
    adaptive_routing = { failover_across_pools = true }
  }
}
```

</details>

<details><summary><strong>8 · Deliberate grey-cloud (DNS-only) LB</strong></summary>

```hcl
module "lb" {
  source  = "git::https://github.com/microsoftexpert/terraform-cloudflare-load-balancer.git?ref=v1.0.0"
  zone_id = var.zone_id
  load_balancer = {
    name          = "tcp.example.com"
    default_pools = [var.pool_id]
    fallback_pool = var.pool_id
    proxied       = false
    ttl           = 30
  }
}
```

> ⚠️ `proxied = false` forgoes Cloudflare's edge protections; set an explicit `ttl` for DNS-only LBs.
</details>

<details><summary><strong>9 · Dynamic latency steering</strong></summary>

```hcl
module "lb" {
  source  = "git::https://github.com/microsoftexpert/terraform-cloudflare-load-balancer.git?ref=v1.0.0"
  zone_id = var.zone_id
  load_balancer = {
    name            = "www.example.com"
    default_pools   = [var.pool_a, var.pool_b]
    fallback_pool   = var.pool_a
    steering_policy = "dynamic_latency"
  }
}
```

</details>

<details><summary><strong>10 · Many load balancers (for_each)</strong></summary>

```hcl
module "lb" {
  source   = "git::https://github.com/microsoftexpert/terraform-cloudflare-load-balancer.git?ref=v1.0.0"
  for_each = { www = var.web_pool_id, api = var.api_pool_id }
  zone_id  = var.zone_id
  load_balancer = { name = "${each.key}.example.com", default_pools = [each.value], fallback_pool = each.value }
}
```

</details>

<details><summary><strong>11 · Wiring pool ids from the pool module</strong></summary>

```hcl
module "pool" {
  source     = "git::https://github.com/microsoftexpert/terraform-cloudflare-load-balancer-pool.git?ref=v1.0.0"
  account_id = var.cloudflare_account_id
  pool       = { name = "web", origins = [{ address = "203.0.113.10" }] }
}

module "lb" {
  source  = "git::https://github.com/microsoftexpert/terraform-cloudflare-load-balancer.git?ref=v1.0.0"
  zone_id = var.zone_id
  load_balancer = { name = "www.example.com", default_pools = [module.pool.id], fallback_pool = module.pool.id }
}
```

</details>

<details><summary><strong>12 · Multi-region with weighted fallback</strong></summary>

```hcl
module "lb" {
  source  = "git::https://github.com/microsoftexpert/terraform-cloudflare-load-balancer.git?ref=v1.0.0"
  zone_id = var.zone_id
  load_balancer = {
    name            = "www.example.com"
    default_pools   = [var.us_pool_id, var.eu_pool_id]
    fallback_pool   = var.us_pool_id
    steering_policy = "geo"
    region_pools    = { WNAM = [var.us_pool_id], WEU = [var.eu_pool_id] }
    adaptive_routing = { failover_across_pools = true }
  }
}
```

</details>

<details><summary><strong>13 · 🏗️ End-to-end composition — zone + pools + load balancer</strong></summary>

```hcl
provider "cloudflare" {}

variable "cloudflare_account_id" { type = string }

module "zone" {
  source     = "git::https://github.com/microsoftexpert/terraform-cloudflare-zone.git?ref=v1.0.0"
  account_id = var.cloudflare_account_id
  zone       = { name = "example.com" }
  settings   = { ssl = { value = "strict" }, always_use_https = { value = "on" } }
}

module "us_pool" {
  source     = "git::https://github.com/microsoftexpert/terraform-cloudflare-load-balancer-pool.git?ref=v1.0.0"
  account_id = var.cloudflare_account_id
  pool       = { name = "us", origins = [{ address = "203.0.113.10" }, { address = "203.0.113.11" }] }
}

module "eu_pool" {
  source     = "git::https://github.com/microsoftexpert/terraform-cloudflare-load-balancer-pool.git?ref=v1.0.0"
  account_id = var.cloudflare_account_id
  pool       = { name = "eu", origins = [{ address = "203.0.113.20" }] }
}

module "lb" {
  source  = "git::https://github.com/microsoftexpert/terraform-cloudflare-load-balancer.git?ref=v1.0.0"
  zone_id = module.zone.id
  load_balancer = {
    name            = "www.example.com"
    default_pools   = [module.us_pool.id, module.eu_pool.id]
    fallback_pool   = module.us_pool.id
    steering_policy = "geo"
    region_pools    = { WNAM = [module.us_pool.id], WEU = [module.eu_pool.id] }
  }
}
```

> 🏗️ Zone (identity + TLS) → account-scoped pools (origins + health) → zone-scoped load balancer (steering) — each module owns its layer and hands the next its `id`.
</details>

## 📥 Inputs

| Name | Type | Required | Default | Description |
|---|---|:--:|---|---|
| `zone_id` | `string` | ✅ | — | Zone the load balancer is created on. |
| `load_balancer` | `object({...})` | ✅ | — | Name, pools, steering, and affinity config. |

<details><summary><strong>Full input schema (from <code>variables.tf</code>)</strong></summary>

```hcl
variable "load_balancer" {
  type = object({
    name = string, default_pools = list(string), fallback_pool = string
    description = optional(string), enabled = optional(bool, true), proxied = optional(bool, true)
    steering_policy = optional(string), session_affinity = optional(string), session_affinity_ttl = optional(number)
    session_affinity_attributes = optional(object({ drain_duration, headers, require_all_headers, samesite, secure, zero_downtime_failover }))
    ttl = optional(number), adaptive_routing = optional(object({ failover_across_pools }))
    location_strategy = optional(object({ mode, prefer_ecs })), random_steering = optional(object({ default_weight, pool_weights }))
    country_pools = optional(map(list(string))), region_pools = optional(map(list(string))), pop_pools = optional(map(list(string)))
    networks = optional(list(string)), rules = optional(any) # BETA
  })
  # validation: name non-empty; default_pools non-empty; fallback_pool non-empty
}
```

</details>

## 🧾 Outputs

| Output | Description | Notes |
|---|---|---|
| `id` | Load balancer identifier | Primary reference. |
| `zone_id` | Zone scope (echoed) | For composition. |
| `name` | DNS hostname | — |
| `enabled` | Enabled | — |
| `proxied` | Orange-clouded | — |

## 🧠 Architecture Notes

- **Zone vs account boundary.** The load balancer is zone-scoped; the pools it references are account-scoped. Pool ids are the hand-off — take them from the pool module's `id` output.
- **Steering + failover.** `steering_policy` picks the mechanism (geo/random/latency/…); the geo maps supply per-locality pool orderings; `fallback_pool` is the last resort when everything else is unhealthy.
- **Proxied by default.** Edge protections stay on unless you deliberately grey-cloud (`proxied = false`), in which case set an explicit `ttl`.
- **BETA `rules`.** Typed `any` so it flows through; the provider validates the override structure.

## 🧱 Design Principles

| Concern | Secure/operational default | How to opt out (deliberately) |
|---|---|---|
| `load_balancer.proxied` | `true` (edge protections) | Set `false` for a DNS-only LB. |
| `load_balancer.enabled` | `true` | Set `false` to disable. |
| Pools | `default_pools` + `fallback_pool` required | n/a — a poolless LB is rejected. |
| `session_affinity_attributes.secure` | `"Always"` recommended | Leave default. |
| Secrets | None accepted or emitted | n/a. |

## 🚀 Runbook

```bash
terraform init -backend=false
terraform validate
terraform fmt -check
```

- Pin by immutable tag `?ref=v1.0.0`, never a branch.

## 🧪 Testing

- ✅ `terraform validate` — parses `load_balancer`, enforces name/pools/fallback presence.
- ✅ `terraform fmt -check` — canonical formatting.
- ⛔ Not offline: pool-id validity, steering-policy acceptance, and Load Balancing entitlement are checked at a real `plan`/`apply`.

## 💬 Example Output

```text
$ terraform output
enabled = true
id      = "699d98642c564d2e855e9661899b7252"
name    = "www.example.com"
proxied = true
zone_id = "372e67954025e0ba6aaa6d586b9e0b59"
```

## 🔍 Troubleshooting

| Symptom | Cause | Fix |
|---|---|---|
| `default_pools must list at least one pool ID` | Empty pools | Reference at least one pool id. |
| `fallback_pool must be a pool ID` | Missing fallback | Set a fallback pool id. |
| LB unhealthy / all pools down | Pools misconfigured or monitors failing | Check the pool module + its monitor. |
| Geo map ignored | `steering_policy` not `geo` | Set `steering_policy = "geo"`. |
| Apply fails: Load Balancing not enabled | Account/zone lacks LB | Enable Load Balancing. |
| Provider auth error | No/insufficient token | Configure the provider with a Load Balancers token. |

## 🔗 Related Docs

- Cloudflare provider — [`cloudflare_load_balancer`](https://registry.terraform.io/providers/cloudflare/cloudflare/latest/docs/resources/load_balancer)
- Sibling modules: `terraform-cloudflare-load-balancer-pool`, `terraform-cloudflare-zone`
- This module's `SCOPE.md` — the cross-module contract.

---

> 🧡 *"Infrastructure as Code should be standardized, consistent, and secure."*
