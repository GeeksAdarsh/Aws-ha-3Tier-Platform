resource "random_id" "bucket" {
  byte_length = 4
}

resource "aws_s3_bucket" "static" {
  bucket = "${var.name_prefix}-static-${data.aws_caller_identity.current.account_id}-${random_id.bucket.hex}"

  tags = { Name = "${var.name_prefix}-static" }
}

resource "aws_s3_bucket_public_access_block" "static" {
  bucket = aws_s3_bucket.static.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_versioning" "static" {
  bucket = aws_s3_bucket.static.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "static" {
  bucket = aws_s3_bucket.static.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_object" "style" {
  bucket       = aws_s3_bucket.static.id
  key          = "static/style.css"
  source       = "${path.module}/../app/static/style.css"
  etag         = filemd5("${path.module}/../app/static/style.css")
  content_type = "text/css"
}
