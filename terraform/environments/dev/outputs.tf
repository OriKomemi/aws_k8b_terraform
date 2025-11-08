# VPC Outputs
output "vpc_id" {
  description = "VPC ID"
  value       = module.vpc.vpc_id
}

output "public_subnet_ids" {
  description = "Public subnet IDs"
  value       = module.vpc.public_subnet_ids
}

output "private_subnet_ids" {
  description = "Private subnet IDs"
  value       = module.vpc.private_subnet_ids
}

# EKS Outputs
output "eks_cluster_name" {
  description = "EKS cluster name"
  value       = module.eks.cluster_name
}

output "eks_cluster_endpoint" {
  description = "EKS cluster endpoint"
  value       = module.eks.cluster_endpoint
}

output "eks_cluster_security_group_id" {
  description = "EKS cluster security group ID"
  value       = module.eks.cluster_security_group_id
}

output "configure_kubectl" {
  description = "Command to configure kubectl"
  value       = "aws eks update-kubeconfig --region ${var.aws_region} --name ${module.eks.cluster_name}"
}

output "aws_load_balancer_controller_role_arn" {
  description = "ARN of IAM role for AWS Load Balancer Controller"
  value       = module.eks.aws_load_balancer_controller_role_arn
}

# RDS Outputs (Optional - uncomment if using RDS module)
# output "rds_endpoint" {
#   description = "RDS instance endpoint"
#   value       = module.rds.db_instance_endpoint
# }
#
# output "rds_address" {
#   description = "RDS instance address"
#   value       = module.rds.db_instance_address
# }
#
# output "rds_port" {
#   description = "RDS instance port"
#   value       = module.rds.db_instance_port
# }
#
# output "rds_database_name" {
#   description = "RDS database name"
#   value       = module.rds.db_name
# }
#
# output "rds_password_secret_arn" {
#   description = "ARN of secret containing RDS password"
#   value       = module.rds.db_password_secret_arn
# }
