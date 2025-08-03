provider "kubernetes" {
  host                   = module.eks.cluster_endpoint
  cluster_ca_certificate = base64decode(module.eks.cluster_certificate_authority_data)
  token                  = data.aws_eks_cluster_auth.cluster.token
}

resource "kubernetes_secret" "mongodb_uri" {
  metadata {
    name      = "mongodb-uri-secret"
    namespace = "default"
  }

  data = {
    MONGODB_URI = bW9uZ29kYjovL2FkbWluOmJhbWJpWXVuYTEyJTQwJTIxQDEwLjUwLjAuMjA3OjI3MDE3L2dvLW1vbmdvZGI/YXV0aFNvdXJjZT1hZG1pbg==
  }

  type = "Opaque"
}
