module "vpc" {
  source          = "./modules/vpc"
  name            = "main"
  vpc_cidr        = "10.0.0.0/16"
  public_subnets  = { public-0 = "10.0.1.0/24", public-1 = "10.0.2.0/24" }
  private_subnets = { private-0 = "10.0.3.0/24", private-1 = "10.0.4.0/24" }
}

module "eks1" {
  source          = "./modules/eks"
  cluster_name    = "eks-cluster-1"
  vpc_id          = module.vpc.vpc_id
  subnet_ids      = module.vpc.private_subnets
}

module "eks2" {
  source          = "./modules/eks"
  cluster_name    = "eks-cluster-2"
  vpc_id          = module.vpc.vpc_id
  subnet_ids      = concat(module.vpc.private_subnets,module.vpc.public_subnets)
}

module "ec2" {
  source        = "./modules/ec2"
  name          = "bastion-ec2"
  ami           = "ami-08c40ec9ead489470" # Amazon Linux 2
  subnet_id     = module.vpc.public_subnets[0]
  instance_type = "t2.micro"
}
