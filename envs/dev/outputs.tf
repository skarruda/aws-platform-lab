output "site_url" {
  description = "Public URL of the static site."
  value       = module.site.url
}

output "bucket_name" {
  value = module.site.bucket_name
}

output "distribution_id" {
  description = "Used by the pipeline to invalidate the CloudFront cache."
  value       = module.site.distribution_id
}
