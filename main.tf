# Define the MongoDB Atlas Provider
terraform {
  required_providers {
    mongodbatlas = {
      source = "mongodb/mongodbatlas"
    }
  }
  required_version = ">= 0.13"
}

provider "mongodbatlas" {
  public_key  = var.MONGODB_ATLAS_PUBLIC_KEY
  private_key = var.MONGODB_ATLAS_PRIVATE_KEY
}


# Create a Project
resource "mongodbatlas_project" "myproject" {
  name        = "My Project"
  org_id      = var.MONGODB_ATLAS_ORGANIZATION_ID
}


# Create an Atlas Cluster
resource "mongodbatlas_cluster" "mycluster" {
  project_id = mongodbatlas_project.myproject.id
  name = "mycluster"
  cluster_type = "REPLICASET"
  provider_name = "TENANT"
  backing_provider_name = "AWS"
  provider_region_name = "US_EAST_1"
  provider_instance_size_name = "M0"
}


# Create a Database User
resource "mongodbatlas_database_user" "bob" {
  project_id = mongodbatlas_project.myproject.id
  username = "bob"
  password = var.DB_PASSWORD
  auth_database_name = "admin"
  roles {
    role_name = "readWrite"
    database_name = "db"
  }

  depends_on=[mongodbatlas_cluster.mycluster]
}


# Open up your IP Access List to all, but this comes with significant potential risk.
locals {
    cidr_block_list = [
      "0.0.0.0/1",
      "128.0.0.0/1"
    ]
}

resource "mongodbatlas_project_ip_access_list" "cidr" {
  count = length(local.cidr_block_list)
  project_id = mongodbatlas_project.myproject.id
  cidr_block = local.cidr_block_list[count.index]
  comment = "Allow all IPv4 addrresses - part ${count.index + 1}"
}