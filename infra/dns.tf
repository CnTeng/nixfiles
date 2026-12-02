locals {
  dns_records = {
    "@"    = { content = module.host["hcde"].ipv4 }
    anki   = { content = module.host["hcde"].ipv4 }
    atuin  = { content = module.host["hcde"].ipv4 }
    id     = { content = module.host["hcde"].ipv4 }
    niks3  = { content = module.host["hcde"].ipv4 }
    rss    = { content = module.host["hcde"].ipv4 }
    vault  = { content = module.host["hcde"].ipv4 }
    webdav = { content = module.host["hcde"].ipv4 }
    wiki   = { content = module.host["hcde"].ipv4 }
    www    = { content = module.host["hcde"].ipv4 }
  }
}

resource "cloudflare_dns_record" "records" {
  for_each = local.dns_records

  zone_id = local.cf_main_zone.id
  name    = each.key == "@" ? local.cf_main_zone.name : "${each.key}.${local.cf_main_zone.name}"
  ttl     = 1
  type    = "A"
  content = each.value.content
  proxied = lookup(each.value, "proxied", true)
}
