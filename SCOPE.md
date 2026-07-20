# SCOPE.md — terraform-cloudflare-load-balancer

## Design intent

Manage a single zone-scoped load balancer as a standalone primitive. It steers a
DNS hostname across account-scoped origin pools (referenced by id) with
health-aware failover and optional geo-steering. Proxied-by-default keeps edge
protections on unless a caller deliberately grey-clouds it.

## In scope

- `cloudflare_load_balancer.this` — one load balancer (single keystone).

## Out of scope / consumed by id

- `cloudflare_load_balancer_pool` — created by `terraform-cloudflare-load-balancer-pool`; consumed by id in `default_pools`/geo pools/`fallback_pool`.
- `cloudflare_zone` — created by `terraform-cloudflare-zone`; consumed as `zone_id`.
- Health monitors — attached to pools, not to the load balancer.

## Consumes

| Input | Type | Source module |
|---|---|---|
| zone_id | string | `terraform-cloudflare-zone` (`id` output) or any zone |
| load_balancer | object({ name, default_pools, fallback_pool, steering..., pools maps, ... }) | caller; pool ids from `terraform-cloudflare-load-balancer-pool` |

## 🔑 Required Cloudflare API Token Permissions

- Load Balancers Read
- Load Balancers Write

## Cloudflare Prerequisites

- The zone exists (Load Balancing enabled) and its `zone_id` is known.
- The origin pools already exist; their ids are referenced here.

## Emits

| Output | Description | Consumed by |
|---|---|---|
| id | Load balancer identifier | audit |
| zone_id | Zone scope (echoed) | composition |
| name | DNS hostname | DNS / audit |
| enabled | Whether it's enabled | posture checks |
| proxied | Orange-clouded or not | posture checks |

## Provider gotchas

- `default_pools` and `fallback_pool` are required and reference account-scoped pool ids — the load balancer crosses the zone/account boundary via those ids.
- Geo-steering maps (`country_pools`/`region_pools`/`pop_pools`) map codes to ordered pool-id lists; `steering_policy` selects the mechanism.
- `rules` is a BETA field, typed `any`; the provider validates its structure.
- `proxied` follows the DNS orange/grey-cloud model.

## Design decisions

- Per this module suite's secure-by-default convention, `proxied` defaults to `true` (edge protections on); a caller sets `false` deliberately for a DNS-only load balancer, and `session_affinity_attributes.secure = "Always"` is the recommended cookie hardening.
- Per this suite's typing convention, `default_pools` and `fallback_pool` are required and validated non-empty; the affinity/steering objects are typed, while the BETA `rules` field is `any` (the provider validates).
- Per this suite's identity convention, the load balancer `id` is emitted first, with `zone_id` echoed for composition.
- No universal tail: `cloudflare_load_balancer` has neither a `tags` nor a `timeouts` field, and none is added.
