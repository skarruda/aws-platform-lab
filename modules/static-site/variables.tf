variable "name_prefix" {
  description = "Prefix for resource names, e.g. aws-platform-lab-dev."
  type        = string
}

variable "source_dir" {
  description = "Local directory whose files are uploaded to the site bucket."
  type        = string
}
