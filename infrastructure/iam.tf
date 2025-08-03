# EKS Cluster Role
resource "aws_iam_role" "eks_cluster_role" {
  name = "${var.cluster_name}-cluster-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [{
      Effect    = "Allow",
      Principal = { Service = "eks.amazonaws.com" },
      Action    = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy_attachment" "eks_cluster_policy" {
  role       = aws_iam_role.eks_cluster_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSClusterPolicy"
}

# EKS Node Group Role
resource "aws_iam_role" "eks_node_role" {
  name = "${var.cluster_name}-node-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [{
      Effect    = "Allow",
      Principal = { Service = "ec2.amazonaws.com" },
      Action    = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy_attachment" "eks_worker_node_policy" {
  role       = aws_iam_role.eks_node_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSWorkerNodePolicy"
}

resource "aws_iam_role_policy_attachment" "eks_cni_policy" {
  role       = aws_iam_role.eks_node_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKS_CNI_Policy"
}

resource "aws_iam_role_policy_attachment" "eks_ecr_readonly" {
  role       = aws_iam_role.eks_node_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly"
}



#  Create an IAM Role for EC2 with S3 write permissions:
resource "aws_iam_role" "ec2_mongo_backup_role" {
  name = "ec2-mongo-backup-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Service = "ec2.amazonaws.com"
      }
      Action = "sts:AssumeRole"
    }]
  })
}


# Create an IAM Policy with S3 access scoped to your backup bucket:
data "aws_s3_bucket" "mongo_backup_bucket" {
  bucket = var.mongo_backup_s3_bucket_name
}

resource "aws_iam_policy" "ec2_mongo_backup_policy" {
  name        = "ec2-mongo-backup-s3-policy"
  description = "Allow EC2 instance to upload MongoDB backups to S3"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:PutObject",
          "s3:PutObjectAcl",
          "s3:ListBucket"
        ]
        Resource = [
          data.aws_s3_bucket.mongo_backup_bucket.arn,
          "${data.aws_s3_bucket.mongo_backup_bucket.arn}/*"
        ]
      }
    ]
  })
}

# Attach the policy to the IAM Role:
resource "aws_iam_role_policy_attachment" "ec2_mongo_backup_policy_attach" {
  role       = aws_iam_role.ec2_mongo_backup_role.name
  policy_arn = aws_iam_policy.ec2_mongo_backup_policy.arn
}

# Attach the IAM Role to your EC2 instance (example):
resource "aws_instance" "mongodb" {
  ami           = var.mongodb_ami
  instance_type = var.mongodb_instance_type
  subnet_id     = var.public_subnet_id
  key_name      = var.key_name
  security_groups = [var.mongodb_security_group]

  iam_instance_profile = aws_iam_instance_profile.ec2_mongo_backup_profile.name

  tags = {
    Name = "MongoDB-Instance"
  }
}
# Create an instance profile to associate the role with the EC2 instance:
resource "aws_iam_instance_profile" "ec2_mongo_backup_profile" {
  name = "ec2-mongo-backup-instance-profile"
  role = aws_iam_role.ec2_mongo_backup_role.name
}

