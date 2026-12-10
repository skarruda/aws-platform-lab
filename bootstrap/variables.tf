variable "region" {
  description = "AWS region used by the lab."
  type        = string
  default     = "ca-central-1"
}

variable "project" {
  description = "Project name, used as a prefix for resource names."
  type        = string
  default     = "aws-platform-lab"
}

variable "github_repo" {
  description = "GitHub repository allowed to assume the deploy roles, as owner/name."
  type        = string

  validation {
    condition     = can(regex("^[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+$", var.github_repo))
    error_message = "github_repo must look like owner/name."
  }
}

variable "budget_email" {
  description = "E-mail that receives AWS Budgets alerts."
  type        = string
}

variable "monthly_budget_usd" {
  description = "Monthly gross cost budget (credits excluded) in USD."
  type        = number
  default     = 10
}
