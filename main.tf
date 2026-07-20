# ── Keystone: a load balancer ──────────────────────────────────────────────────
# Steers traffic across account-scoped pools (referenced by id). Geo-steering
# maps and the affinity/steering objects are v5 nested attributes assigned
# directly; the BETA `rules` field flows through as-is.
resource "cloudflare_load_balancer" "this" {
  zone_id       = var.zone_id
  name          = var.load_balancer.name
  default_pools = var.load_balancer.default_pools
  fallback_pool = var.load_balancer.fallback_pool
  enabled       = var.load_balancer.enabled
  proxied       = var.load_balancer.proxied
  description   = try(var.load_balancer.description, null)

  steering_policy             = try(var.load_balancer.steering_policy, null)
  session_affinity            = try(var.load_balancer.session_affinity, null)
  session_affinity_ttl        = try(var.load_balancer.session_affinity_ttl, null)
  session_affinity_attributes = try(var.load_balancer.session_affinity_attributes, null)
  ttl                         = try(var.load_balancer.ttl, null)
  adaptive_routing            = try(var.load_balancer.adaptive_routing, null)
  location_strategy           = try(var.load_balancer.location_strategy, null)
  random_steering             = try(var.load_balancer.random_steering, null)
  country_pools               = try(var.load_balancer.country_pools, null)
  region_pools                = try(var.load_balancer.region_pools, null)
  pop_pools                   = try(var.load_balancer.pop_pools, null)
  networks                    = try(var.load_balancer.networks, null)
  rules                       = try(var.load_balancer.rules, null)
}
