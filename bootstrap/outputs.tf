output "state_bucket" {
  value = aws_s3_bucket.state.id
}

output "plan_role_arn" {
  value = aws_iam_role.plan.arn
}

output "deploy_role_arn" {
  value = aws_iam_role.deploy.arn
}

output "boundary_policy_arn" {
  value = aws_iam_policy.boundary.arn
}

output "operator_role_arn" {
  value = aws_iam_role.operator.arn
}
