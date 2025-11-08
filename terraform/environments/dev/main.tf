terraform {
  required_version = ">= 1.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.5"
    }
    tls = {
      source  = "hashicorp/tls"
      version = "~> 4.0"
    }
  }

  # Optional: Configure S3 backend for state storage
  # backend "s3" {
  #   bucket         = "your-terraform-state-bucket"
  #   key            = "task-manager/dev/terraform.tfstate"
  #   region         = "us-west-2"
  #   encrypt        = true
  #   dynamodb_table = "terraform-state-lock"
  # }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project     = var.project_name
      Environment = var.environment
      ManagedBy   = "Terraform"
    }
  }
}

locals {
  cluster_name = "${var.project_name}-${var.environment}-eks"
  common_tags = {
    Project     = var.project_name
    Environment = var.environment
  }
}

# VPC Module
module "vpc" {
  source = "../../modules/vpc"

  project_name         = var.project_name
  cluster_name         = local.cluster_name
  vpc_cidr             = var.vpc_cidr
  availability_zones   = var.availability_zones
  public_subnet_cidrs  = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs
  enable_nat_gateway   = var.enable_nat_gateway

  tags = local.common_tags
}

# EKS Module
module "eks" {
  source = "../../modules/eks"

  cluster_name       = local.cluster_name
  kubernetes_version = var.kubernetes_version
  vpc_id             = module.vpc.vpc_id
  private_subnet_ids = module.vpc.private_subnet_ids
  public_subnet_ids  = module.vpc.public_subnet_ids

  desired_size   = var.eks_desired_size
  min_size       = var.eks_min_size
  max_size       = var.eks_max_size
  instance_types = var.eks_instance_types
  capacity_type  = var.eks_capacity_type
  disk_size      = var.eks_disk_size

  tags = local.common_tags

  depends_on = [module.vpc]
}

# RDS Module (Optional - uncomment if you want to use RDS instead of K8s PostgreSQL)
# module "rds" {
#   source = "../../modules/rds"
#
#   project_name           = var.project_name
#   vpc_id                 = module.vpc.vpc_id
#   private_subnet_ids     = module.vpc.private_subnet_ids
#   eks_security_group_id  = module.eks.cluster_security_group_id
#
#   postgres_version        = var.rds_postgres_version
#   instance_class          = var.rds_instance_class
#   allocated_storage       = var.rds_allocated_storage
#   max_allocated_storage   = var.rds_max_allocated_storage
#   database_name           = var.rds_database_name
#   master_username         = var.rds_master_username
#   backup_retention_period = var.rds_backup_retention_period
#   skip_final_snapshot     = var.rds_skip_final_snapshot
#   deletion_protection     = var.rds_deletion_protection
#
#   tags = local.common_tags
#
#   depends_on = [module.vpc, module.eks]
# }
