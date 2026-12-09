variable "cdn_frontdoor_routes" {
  description = <<EOT
Map of cdn_frontdoor_routes, attributes below
Required:
    - cdn_frontdoor_endpoint_id
    - cdn_frontdoor_origin_group_id
    - name
    - patterns_to_match
    - supported_protocols
Optional:
    - cdn_frontdoor_custom_domain_ids
    - cdn_frontdoor_origin_ids
    - cdn_frontdoor_origin_path
    - cdn_frontdoor_rule_set_ids
    - enabled
    - forwarding_protocol
    - https_redirect_enabled
    - link_to_default_domain
    - cache (block):
        - compression_enabled (optional)
        - content_types_to_compress (optional)
        - query_string_caching_behavior (optional)
        - query_strings (optional)
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    cdn_frontdoor_endpoint_id       = string
    cdn_frontdoor_origin_group_id   = string
    name                            = string
    patterns_to_match               = list(string)
    supported_protocols             = set(string)
    cdn_frontdoor_custom_domain_ids = optional(set(string))
    cdn_frontdoor_origin_ids        = optional(list(string))
    cdn_frontdoor_origin_path       = optional(string)
    cdn_frontdoor_rule_set_ids      = optional(set(string))
    enabled                         = optional(bool)
    forwarding_protocol             = optional(string)
    https_redirect_enabled          = optional(bool)
    link_to_default_domain          = optional(bool)
    cache = optional(object({
      compression_enabled           = optional(bool)
      content_types_to_compress     = optional(list(string))
      query_string_caching_behavior = optional(string)
      query_strings                 = optional(list(string))
    }))
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.cdn_frontdoor_routes : (
        v.cache == null || (v.cache.query_strings == null || (alltrue([for x in v.cache.query_strings : !strcontains(x, ",")])))
      )
    ])
    error_message = "must not contain any of: ,"
  }
  validation {
    condition = alltrue([
      for k, v in var.cdn_frontdoor_routes : (
        v.cache == null || (v.cache.query_string_caching_behavior == null || (contains(["IgnoreQueryString", "IgnoreSpecifiedQueryStrings", "IncludeSpecifiedQueryStrings", "UseQueryString"], v.cache.query_string_caching_behavior)))
      )
    ])
    error_message = "must be one of: IgnoreQueryString, IgnoreSpecifiedQueryStrings, IncludeSpecifiedQueryStrings, UseQueryString"
  }
  validation {
    condition = alltrue([
      for k, v in var.cdn_frontdoor_routes : (
        v.cache == null || (v.cache.content_types_to_compress == null || (alltrue([for x in v.cache.content_types_to_compress : contains(["application/eot", "application/font", "application/font-sfnt", "application/javascript", "application/json", "application/opentype", "application/otf", "application/pkcs7-mime", "application/truetype", "application/ttf", "application/vnd.ms-fontobject", "application/xhtml+xml", "application/xml", "application/xml+rss", "application/x-font-opentype", "application/x-font-truetype", "application/x-font-ttf", "application/x-httpd-cgi", "application/x-mpegurl", "application/x-opentype", "application/x-otf", "application/x-perl", "application/x-ttf", "application/x-javascript", "font/eot", "font/ttf", "font/otf", "font/opentype", "image/svg+xml", "text/css", "text/csv", "text/html", "text/javascript", "text/js", "text/plain", "text/richtext", "text/tab-separated-values", "text/xml", "text/x-script", "text/x-component", "text/x-java-source"], x)])))
      )
    ])
    error_message = "must be one of: application/eot, application/font, application/font-sfnt, application/javascript, application/json, application/opentype, application/otf, application/pkcs7-mime, application/truetype, application/ttf, application/vnd.ms-fontobject, application/xhtml+xml, application/xml, application/xml+rss, application/x-font-opentype, application/x-font-truetype, application/x-font-ttf, application/x-httpd-cgi, application/x-mpegurl, application/x-opentype, application/x-otf, application/x-perl, application/x-ttf, application/x-javascript, font/eot, font/ttf, font/otf, font/opentype, image/svg+xml, text/css, text/csv, text/html, text/javascript, text/js, text/plain, text/richtext, text/tab-separated-values, text/xml, text/x-script, text/x-component, text/x-java-source"
  }
  validation {
    condition = alltrue([
      for k, v in var.cdn_frontdoor_routes : (
        v.forwarding_protocol == null || (contains(["HttpOnly", "HttpsOnly", "MatchRequest"], v.forwarding_protocol))
      )
    ])
    error_message = "must be one of: HttpOnly, HttpsOnly, MatchRequest"
  }
  validation {
    condition = alltrue([
      for k, v in var.cdn_frontdoor_routes : (
        alltrue([for x in v.supported_protocols : contains(["Http", "Https"], x)])
      )
    ])
    error_message = "must be one of: Http, Https"
  }
  # Note: 11 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

