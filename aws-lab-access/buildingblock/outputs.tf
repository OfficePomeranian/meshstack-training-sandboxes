locals {
  sign_in_url = "https://${var.account_id}.signin.aws.amazon.com/console"
  bucket_url  = "https://${var.region}.console.aws.amazon.com/s3/buckets/${aws_s3_bucket.lab.id}?region=${var.region}"
}

output "sign_in_url" {
  description = "AWS Console sign-in page of the trainee's account."
  value       = local.sign_in_url
}

output "username" {
  description = "IAM user name for the console sign-in."
  value       = aws_iam_user.trainee.name
}

# meshStack has no sensitive outputs, so the password is a plain output that the training site reads
# through the API. Fine for a short-lived sandbox account; not a pattern for anything long-lived.
output "password" {
  description = "Console password of the IAM user."
  value       = nonsensitive(aws_iam_user_login_profile.trainee.password)
}

output "console_access_key_id" {
  description = "Access key of the IAM user, for one-click console sign-in through the training site."
  value       = aws_iam_access_key.trainee.id
}

# Plain for the same reason as the password.
output "console_secret_access_key" {
  description = "Secret of the access key, for one-click console sign-in through the training site."
  value       = nonsensitive(aws_iam_access_key.trainee.secret)
}

output "bucket_name" {
  description = "S3 bucket with the lab files."
  value       = aws_s3_bucket.lab.id
}

output "bucket_url" {
  description = "AWS Console link to the lab bucket."
  value       = local.bucket_url
}

output "summary" {
  description = "Markdown summary shown in meshStack."
  value = templatefile("${path.module}/SUMMARY.md.tftpl", {
    account_id  = var.account_id
    sign_in_url = local.sign_in_url
    username    = aws_iam_user.trainee.name
    bucket_name = aws_s3_bucket.lab.id
    bucket_url  = local.bucket_url
    lab         = var.lab
  })
}
