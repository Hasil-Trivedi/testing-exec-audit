output "update_kubeconfig" {
  value = "aws eks update-kubeconfig --region ${var.region} --name ${module.eks.cluster_name}"
}

output "log_group_name" {
  value = aws_cloudwatch_log_group.tetragon_audit.name
}

output "fluentbit_role_arn" {
  value = aws_iam_role.fluentbit.arn
}

output "fluentbit_service_account" {
  value = "${var.fluentbit_namespace}/${var.fluentbit_service_account}"
}