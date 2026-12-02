variable "region" {
  type    = string
  default = "ap-south-1"
}

variable "cluster_name" {
  type    = string
  default = "tetragon-audit-test"
}

variable "kubernetes_version" {
  type        = string
  default     = "1.34"
  description = "Must be a version EKS currently supports in your region."
}

variable "vpc_cidr" {
  type    = string
  default = "10.0.0.0/16"
}

variable "node_instance_type" {
  type    = string
  default = "t3.medium"
}

variable "node_count" {
  type    = number
  default = 2
}

variable "cluster_endpoint_public_access_cidrs" {
  type        = list(string)
  default     = ["0.0.0.0/0"]
  description = "Who can reach the cluster API. Restrict to your IP, e.g. [\"1.2.3.4/32\"]."
}

variable "fluentbit_namespace" {
  type    = string
  default = "fluentbit"
}

variable "fluentbit_service_account" {
  type    = string
  default = "fluent-bit"
}

variable "log_retention_days" {
  type    = number
  default = 90
}