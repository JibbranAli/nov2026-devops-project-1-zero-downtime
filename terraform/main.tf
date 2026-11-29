data "aws_vpc" "default" {
    default = true

}

data "aws_subnets" "default" {
    filter {
        name = "vpc-id"
        values = [data.aws_vpc.default.id] 
    }
    filter {
        name = "default-for-az"
        values = ["true"]

    } 

}


data "aws_subnets" "node_a" {
    vpc_id = data.aws_vpc.default.id
    availability_zone = "${var.aws_region}a"
    default_for_az = true
}

data "aws_subnets" "node_b" {
    vpc_id = data.aws_vpc.default.id
    availability_zone = "${var.aws_region}b"
    default_for_az = true
}

#-----------SG 

data "aws_security_group" "docker" {
    name = "devops-project-docker-sg"
    vpc_id = data.aws_vpc.default.id
}
data "aws_security_group" "runner" {
    name = "devops-project-runner-sg"
    vpc_id = data.aws_vpc.default.id
}


data "aws_iam_role" "admin" {
    name = "devops-project-admin-role"

}

data "aws_iam_role" "runner" {
    name = "devops-project-runner-role"

}
data "aws_iam_role" "cluster" {
    name = "devops-project-eks-cluster-role"

}
data "aws_iam_role" "node" {
    name = "devops-project-eks-node-role"
}



resource "aws_ec2_tag" "elb" {
    for_each = toset(data.aws_subnets.default.ids)
    resource_id = each.value
    key = "kuberneets.io/role/elb"
    value = "1"
}

resource "aws_eks_cluster" "this" {
    name = "var.cluster_name"
    version = "var.kubernetes_version"
    role_arn = data.aws_iam_role.cluster.arn

  access_config {
    authentication_mode = "API"
    bootstrap_cluster_creator_admin_permissions = true
  }

  upgrade_policy {
    support_type = "STANDARD"
  }

  vpc_config {
    subnet_ids = data.aws_subnets.default.ids
    endpoint_private_access = true
    endpoint_public_access = true
    public_access_cidrs = ["0.0.0.0/0"]
  }

}

resource "aws_eks_node_group"  "nodes" {
    cluster_name    = aws_eks_cluster.this.name 
    node_group_name = "devops-project-prod-nodes"
    node_role_arn   = data.aws_iam_role.node.arn
    subnet_ids      = [data.aws_subnets.node_a.id , data.aws_subnets.node_b.id]


    ami_type        = "AL2023_x86_64_STANDARD"
    capacity_type   = "ON_DEMAND"
    instance_types  = [var.node_instance_type]
    disk_size       = 20



    scaling_config {
        desired_size = var.node_desired_size
        max_size     = 2
        min_size     = 1

    }

    update_config {
        max_unavailable = 1 
    }

}
