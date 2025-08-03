variable "cluster_name" {
  default = "cluster-sjung-2"
}

variable "aws_region" {
  description = "AWS region to deploy resources"
  type        = string
  default     = "us-east-1"
}

variable "node_group_name" {
  default = "nodes-sjung-2"
}

variable "kubernetes_version" {
  default = "1.29"
}

variable "private_subnet_ids" {
  type = list(string)
  default = [
    "subnet-0451a613a7484b53a",
    "subnet-0640478c3f1205027"
  ]
}

variable "mongo_backup_s3_bucket_name" {
  description = "S3 bucket name for MongoDB backups"
  type        = string
}
variable "mongodb_ami" {
  description = "AMI ID for MongoDB EC2 instance"
  type        = string
}
variable "mongodb_instance_type" {
  description = "EC2 instance type for MongoDB"
  type        = string
  default     = "t2.micro"
}
variable "public_subnet_id" {
  description = "Subnet ID for MongoDB EC2 instance (public subnet)"
  type        = string
}
variable "key_name" {
  description = "Key pair name for SSH access"
  type        = string
}
variable "mongodb_security_group" {
  description = "Security group for MongoDB EC2 instance"
  type        = string
}

