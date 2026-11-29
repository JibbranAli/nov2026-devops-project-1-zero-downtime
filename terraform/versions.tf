terraform {
    required_version= ">1.6"
    required_providers {
        aws = {

            source = "hashcorp/aws"
            version = "~>6.0"

        }
    }
}

provider "aws" {
    region = var.aws_region

}