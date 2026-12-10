output "state_bucket_name" {
  description = "Bucket that holds the remote state for the other stacks."
  value       = aws_s3_bucket.state.id
}

output "plan_role_arn" {
  value = aws_iam_role.plan.arn
}

output "apply_role_arn" {
  value = aws_iam_role.apply.arn
}

output "github_repository_variables" {
  description = "Create these as GitHub Actions repository VARIABLES (not secrets)."
  value = {
    AWS_REGION         = var.region
    TF_STATE_BUCKET    = aws_s3_bucket.state.id
    AWS_PLAN_ROLE_ARN  = aws_iam_role.plan.arn
    AWS_APPLY_ROLE_ARN = aws_iam_role.apply.arn
  }
}
