resource "aws_s3_bucket" "ecomm_bucket" {
  bucket = "waqcas-ecommerce-bucket"
  force_destroy = true

  tags = {
    Name        = "waqcas-bla-bla"
  }
}

resource "aws_s3_bucket_public_access_block" "block_public" {
  bucket = aws_s3_bucket.ecomm_bucket.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true

  depends_on = [
    aws_s3_bucket.ecomm_bucket
  ]
}


# uploading images to s3
resource "terraform_data" "upload_image_to_s3" {
  triggers_replace = {
    always_run = timestamp()
  }
  provisioner "local-exec" {
    command = "bash ${path.module}/application-code/data/upload-images-to-s3-bucket.sh ${aws_s3_bucket.ecomm_bucket.bucket} ${var.region}"
  }

  depends_on = [
    aws_s3_bucket_public_access_block.block_public
  ]
}

resource "aws_cloudfront_origin_access_control" "oac" {
  name                              = "ecommerce-application-oac-1"
  description                       = "OAC for ecommerce-distribution S3 origin"
  origin_access_control_origin_type = "s3"
  signing_behavior                  = "always"
  signing_protocol                  = "sigv4"
}

# 4. CloudFront Distribution
resource "aws_cloudfront_distribution" "cdn" {
  enabled             = true
  is_ipv6_enabled     = true
  comment             = "ecommerce-distribution-1"
  default_root_object = "index.html"

  # S3 Origin Configuration
  origin {                     
    domain_name              = aws_s3_bucket.ecomm_bucket.bucket_regional_domain_name
    origin_id                = "S3-${aws_s3_bucket.ecomm_bucket.bucket}"
    origin_access_control_id = aws_cloudfront_origin_access_control.oac.id
  }

  default_cache_behavior {
    allowed_methods  = ["GET", "HEAD", "OPTIONS"]
    cached_methods   = ["GET", "HEAD"]
    target_origin_id = "S3-${aws_s3_bucket.ecomm_bucket.bucket}"

    forwarded_values {
      query_string = false
      cookies {
        forward = "none"
      }
    }

    viewer_protocol_policy = "redirect-to-https"
    min_ttl                = 0
    default_ttl            = 3600
    max_ttl                = 86400
  }

  viewer_certificate {
    cloudfront_default_certificate = true
  }

  restrictions {
    geo_restriction {
      restriction_type = "none"
    }
  }

  web_acl_id = null 

  custom_error_response {
    error_code            = 403
    error_caching_min_ttl = 10
    response_page_path    = "/index.html"
    response_code         = 200
  }

  custom_error_response {
    error_code            = 404
    error_caching_min_ttl = 10
    response_page_path    = "/index.html"
    response_code         = 200
  }

}

resource "aws_s3_bucket_policy" "allow_cloudfront" {
  bucket = aws_s3_bucket.ecomm_bucket.id
           
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "AllowCloudFrontServicePrincipalReadOnly"
        Effect    = "Allow"
        Principal = {
          Service = "cloudfront.amazonaws.com"
        }
        Action   = "s3:GetObject" 
        Resource = "${aws_s3_bucket.ecomm_bucket.arn}/*"
        Condition = {
          StringEquals = {
            "AWS:SourceArn" = aws_cloudfront_distribution.cdn.arn
          }
        }
      }
    ]
  })
}



output "cloudfront_domain_name" {
  value       = aws_cloudfront_distribution.cdn.domain_name
  description = "The domain name of the CloudFront distribution"
}

output "s3_bucket_name" {
  value       = aws_s3_bucket.ecomm_bucket.id
  description = "The name of the S3 bucket"
}

