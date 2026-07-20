variable "zone_id" {
  type        = string
  description = <<-EOT
    Identifier of the zone this load balancer is created on.

    Per-resource scope anchor (a normal module input), not provider
    configuration — the provider block never carries a zone.
  EOT

  validation {
    condition     = length(var.zone_id) > 0
    error_message = "zone_id must be a non-empty Cloudflare zone identifier."
  }
}

variable "load_balancer" {
  description = <<-EOT
    The load balancer to manage. It steers traffic across account-scoped pools
    (referenced by id) with health-aware failover and optional geo-steering.

    object({
      name          = string                     # DNS hostname to associate, e.g. "www.example.com" (REQUIRED)
      default_pools = list(string)                # ordered pool IDs used by default (REQUIRED, non-empty)
      fallback_pool = string                      # pool ID used when all others are unhealthy (REQUIRED)
      description   = optional(string)
      enabled       = optional(bool, true)          # OPERATIONAL DEFAULT true
      proxied       = optional(bool, true)          # SECURE DEFAULT true: orange-cloud through Cloudflare (WAF/DDoS/TLS)
      steering_policy = optional(string)           # "off"|"geo"|"random"|"dynamic_latency"|"proximity"|"least_outstanding_requests"|"least_connections"
      session_affinity      = optional(string)     # "none"|"cookie"|"ip_cookie"|"header"
      session_affinity_ttl  = optional(number)
      session_affinity_attributes = optional(object({
        drain_duration         = optional(number)
        headers                = optional(list(string))
        require_all_headers    = optional(bool)
        samesite               = optional(string)   # "Auto"|"Lax"|"None"|"Strict"
        secure                 = optional(string)   # "Auto"|"Always"|"Never" (Always = Secure cookie)
        zero_downtime_failover = optional(string)
      }))
      ttl = optional(number)                        # DNS TTL for non-proxied LBs
      adaptive_routing = optional(object({
        failover_across_pools = optional(bool)
      }))
      location_strategy = optional(object({
        mode       = optional(string)
        prefer_ecs = optional(string)
      }))
      random_steering = optional(object({
        default_weight = optional(number)
        pool_weights   = optional(map(number))
      }))
      country_pools = optional(map(list(string)))   # country code -> ordered pool IDs
      region_pools  = optional(map(list(string)))   # region code  -> ordered pool IDs
      pop_pools     = optional(map(list(string)))   # (Enterprise) PoP -> ordered pool IDs
      networks      = optional(list(string))
      rules         = optional(any)                 # (BETA) LB rules with condition + overrides; provider validates
    })
  EOT
  type = object({
    name                 = string
    default_pools        = list(string)
    fallback_pool        = string
    description          = optional(string)
    enabled              = optional(bool, true)
    proxied              = optional(bool, true)
    steering_policy      = optional(string)
    session_affinity     = optional(string)
    session_affinity_ttl = optional(number)
    session_affinity_attributes = optional(object({
      drain_duration         = optional(number)
      headers                = optional(list(string))
      require_all_headers    = optional(bool)
      samesite               = optional(string)
      secure                 = optional(string)
      zero_downtime_failover = optional(string)
    }))
    ttl = optional(number)
    adaptive_routing = optional(object({
      failover_across_pools = optional(bool)
    }))
    location_strategy = optional(object({
      mode       = optional(string)
      prefer_ecs = optional(string)
    }))
    random_steering = optional(object({
      default_weight = optional(number)
      pool_weights   = optional(map(number))
    }))
    country_pools = optional(map(list(string)))
    region_pools  = optional(map(list(string)))
    pop_pools     = optional(map(list(string)))
    networks      = optional(list(string))
    rules         = optional(any)
  })

  validation {
    condition     = length(var.load_balancer.name) > 0
    error_message = "load_balancer.name must be a non-empty DNS hostname."
  }

  validation {
    condition     = length(var.load_balancer.default_pools) > 0
    error_message = "load_balancer.default_pools must list at least one pool ID."
  }

  validation {
    condition     = length(var.load_balancer.fallback_pool) > 0
    error_message = "load_balancer.fallback_pool must be a pool ID used when all others are unhealthy."
  }
}
