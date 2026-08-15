resource "aws_s3_bucket" "meetup" {
  bucket = "${var.project_name}-data"

  tags = {
    Name        = "${var.project_name}-data"
    Project     = var.project_name
    Environment = "production"
    ManagedBy   = "Terraform"
  }
}

resource "aws_s3_bucket_public_access_block" "meetup" {
  bucket = aws_s3_bucket.meetup.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_ownership_controls" "meetup" {
  bucket = aws_s3_bucket.meetup.id

  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "meetup" {
  bucket = aws_s3_bucket.meetup.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}
