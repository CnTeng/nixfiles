locals {
  email_rules = {
    me = { from = "me@snakepi.xyz", to = "rxsnakepi@gmail.com" }
  }
}

resource "cloudflare_email_routing_settings" "main" {
  zone_id            = cloudflare_zone.zones["sp_xyz"].id
  support_subaddress = false
}

resource "cloudflare_email_routing_address" "destinations" {
  for_each = toset([for r in local.email_rules : r.to])

  account_id = local.cf_account_id
  email      = each.value
}

resource "cloudflare_email_routing_rule" "rules" {
  for_each = local.email_rules

  zone_id = cloudflare_zone.zones["sp_xyz"].id
  name    = "${each.key} email rule"
  enabled = true

  matchers = [{
    type  = "literal"
    field = "to"
    value = each.value.from
  }]

  actions = [{
    type  = "forward"
    value = [cloudflare_email_routing_address.destinations[each.value.to].email]
  }]
}

resource "resend_domain" "main" {
  name = cloudflare_zone.zones["sp_xyz"].name
}

resource "cloudflare_dns_record" "resend" {
  for_each = { for r in resend_domain.main.records : "${r.record}/${r.type}/${r.name}" => r }

  zone_id  = cloudflare_zone.zones["sp_xyz"].id
  name     = "${each.value.name}.${cloudflare_zone.zones["sp_xyz"].name}"
  ttl      = 1
  type     = each.value.type
  content  = each.value.type == "TXT" ? "\"${each.value.value}\"" : each.value.value
  priority = each.value.priority
  proxied  = false
}

resource "cloudflare_dns_record" "dmarc" {
  zone_id = cloudflare_zone.zones["sp_xyz"].id
  name    = "_dmarc.${cloudflare_zone.zones["sp_xyz"].name}"
  ttl     = 1
  type    = "TXT"
  content = "\"v=DMARC1; p=quarantine;\""
}

resource "resend_domain_verification" "main" {
  domain_id = resend_domain.main.id

  depends_on = [cloudflare_dns_record.resend]
}

resource "resend_api_key" "smtp" {
  name       = "smtp"
  permission = "sending_access"
  domain_id  = resend_domain.main.id
}

locals {
  email_private_output = {
    resend_smtp_token = resend_api_key.smtp.token
  }
}
