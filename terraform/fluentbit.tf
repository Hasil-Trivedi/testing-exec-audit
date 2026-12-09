# 1. Log group that Fluent Bit writes to
resource "aws_cloudwatch_log_group" "tetragon_audit" {
  name              = "/eks/${var.cluster_name}/tetragon-audit"
  retention_in_days = var.log_retention_days
}

# 2. IAM role that only the fluentbit/fluent-bit ServiceAccount can assume (IRSA)
# data "aws_iam_policy_document" "fluentbit_trust" {
#   statement {
#     effect  = "Allow"
#     actions = ["sts:AssumeRoleWithWebIdentity"]

#     principals {
#       type        = "Federated"
#       identifiers = [module.eks.oidc_provider_arn]
#     }

#     condition {
#       test     = "StringEquals"
#       variable = "${module.eks.oidc_provider}:sub"
#       values   = ["system:serviceaccount:${var.fluentbit_namespace}:${var.fluentbit_service_account}"]
#     }

#     condition {
#       test     = "StringEquals"
#       variable = "${module.eks.oidc_provider}:aud"
#       values   = ["sts.amazonaws.com"]
#     }
#   }
# }

# resource "aws_iam_role" "fluentbit" {
#   name               = "${var.cluster_name}-fluentbit"
#   assume_role_policy = data.aws_iam_policy_document.fluentbit_trust.json
# }

# # 3. Permission to write to that one log group only
# data "aws_iam_policy_document" "fluentbit_logs" {
#   statement {
#     effect = "Allow"
#     actions = [
#       "logs:CreateLogStream",
#       "logs:PutLogEvents",
#       "logs:DescribeLogStreams",
#     ]
#     resources = ["${aws_cloudwatch_log_group.tetragon_audit.arn}:*"]
#   }
# }

# resource "aws_iam_role_policy" "fluentbit" {
#   name   = "write-tetragon-audit-logs"
#   role   = aws_iam_role.fluentbit.id
#   policy = data.aws_iam_policy_document.fluentbit_logs.json
# }

# 4. Namespace and ServiceAccount in the cluster, annotated with the role
# resource "kubernetes_namespace_v1" "fluentbit" {
#   metadata {
#     name = var.fluentbit_namespace
#   }

#   depends_on = [module.eks]
# }

# resource "kubernetes_service_account_v1" "fluentbit" {
#   metadata {
#     name      = var.fluentbit_service_account
#     namespace = kubernetes_namespace_v1.fluentbit.metadata[0].name

#     annotations = {
#       "eks.amazonaws.com/role-arn" = aws_iam_role.fluentbit.arn
#     }
#   }
# }