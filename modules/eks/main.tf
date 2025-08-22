module "eks" {
  source          = "terraform-aws-modules/eks/aws"
  cluster_name            = var.cluster_name
  cluster_version         = var.cluster_version  
  vpc_id          = var.vpc_id
  subnet_ids      = var.subnet_ids
  # Enable IAM roles for service accounts (IRSA)
  enable_irsa     = true

  # Managed Node Groups
  eks_managed_node_groups = {
    default = {
      instance_types = ["t3.medium"]
      desired_size   = 2
      min_size       = 1
      max_size       = 3
      capacity_type  = "ON_DEMAND"

      tags = {
        Name = "${var.cluster_name}-node-group"
      }
    }
  }
}

output "cluster_id" {
  value = module.eks.cluster_id
}

output "node_group_role_arn" {
  value = module.eks.eks_managed_node_groups["default"].iam_role_arn
}