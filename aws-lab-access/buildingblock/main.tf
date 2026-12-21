resource "random_id" "suffix" {
  byte_length = 3
}

locals {
  username    = "trainee-${random_id.suffix.hex}"
  bucket_name = "lab-${var.account_id}-${random_id.suffix.hex}"
  lab_dir     = "${path.module}/labs/${var.lab}"

  content_types = {
    md   = "text/markdown"
    txt  = "text/plain"
    csv  = "text/csv"
    json = "application/json"
    html = "text/html"
    py   = "text/x-python"
  }
}

# The trainee signs in to the AWS Console with this user.
resource "aws_iam_user" "trainee" {
  name          = local.username
  path          = "/training/"
  force_destroy = true
}

resource "aws_iam_user_policy_attachment" "trainee" {
  for_each = toset(var.trainee_policy_arns)

  user       = aws_iam_user.trainee.name
  policy_arn = each.value
}

resource "aws_iam_user_login_profile" "trainee" {
  user                    = aws_iam_user.trainee.name
  password_length         = 20
  password_reset_required = false
}

# The training site turns this key into a console sign-in link (sts:GetFederationToken and the AWS
# federation endpoint), so the trainee needs no password. A federated session never has more rights
# than this user.
resource "aws_iam_access_key" "trainee" {
  user = aws_iam_user.trainee.name
}

resource "aws_iam_user_policy" "federation" {
  name = "console-sign-in"
  user = aws_iam_user.trainee.name
  policy = jsonencode({
    Version   = "2012-10-17"
    Statement = [{ Effect = "Allow", Action = "sts:GetFederationToken", Resource = "*" }]
  })
}

resource "aws_s3_bucket" "lab" {
  bucket        = local.bucket_name
  force_destroy = true
}

resource "aws_s3_bucket_public_access_block" "lab" {
  bucket = aws_s3_bucket.lab.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_object" "lab_file" {
  for_each = fileset(local.lab_dir, "**")

  bucket       = aws_s3_bucket.lab.id
  key          = each.value
  source       = "${local.lab_dir}/${each.value}"
  etag         = filemd5("${local.lab_dir}/${each.value}")
  content_type = lookup(local.content_types, reverse(split(".", each.value))[0], "application/octet-stream")
}
