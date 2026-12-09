resource "aws_s3_bucket" "this"{
    bucket = "audit-logs-bucket-hasil"

    tags = {
        Name = "audit-logs-bucket-hasil"
    }
}

resource "aws_s3_bucket_public_access_block" "this" {
    bucket = aws_s3_bucket.this.id
    block_public_acls = true
    block_public_policy = true
    ignore_public_acls = true
    restrict_public_buckets = true
}

resource "aws_s3_bucket_versioning" "this" {
  bucket = aws_s3_bucket.this.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "this" {
  bucket = aws_s3_bucket.this.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

data "aws_iam_policy_document" "fluentbit_s3" {
  statement {
    actions   = ["s3:PutObject"]
    resources = ["${aws_s3_bucket.this.arn}/*"]
  }
}

resource "aws_iam_policy" "fluentbit_s3" {
  name   = "fluentbit-s3-audit-write"
  policy = data.aws_iam_policy_document.fluentbit_s3.json
}

data "aws_iam_policy_document" "fluentbit_trust" {
  statement {
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [module.eks.oidc_provider_arn]
    }

    condition {
      test     = "StringEquals"
      variable = "${module.eks.oidc_provider}:sub"
      values   = ["system:serviceaccount:fluentbit:fluentbit-fluent-bit"]
    }

    condition {
      test     = "StringEquals"
      variable = "${module.eks.oidc_provider}:aud"
      values   = ["sts.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "fluentbit" {
  name               = "fluentbit-s3-audit"
  assume_role_policy = data.aws_iam_policy_document.fluentbit_trust.json
}

resource "aws_iam_role_policy_attachment" "fluentbit_s3" {
  role       = aws_iam_role.fluentbit.name
  policy_arn = aws_iam_policy.fluentbit_s3.arn
}

resource "kubernetes_namespace_v1" "fluentbit" {
  metadata {
    name = var.fluentbit_namespace
  }

  depends_on = [module.eks]
}

resource "kubernetes_service_account_v1" "fluentbit" {
  metadata {
    name      = var.fluentbit_service_account
    namespace = kubernetes_namespace_v1.fluentbit.metadata[0].name

    annotations = {
      "eks.amazonaws.com/role-arn" = aws_iam_role.fluentbit.arn
    }
  }
}
