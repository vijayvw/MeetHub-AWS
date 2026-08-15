output "s3_bucket_name" {
  description = "S3 bucket used by MeetHub AWS"
  value       = aws_s3_bucket.meetup.bucket
}

output "s3_bucket_arn" {
  description = "ARN of the MeetHub S3 bucket"
  value       = aws_s3_bucket.meetup.arn
}

output "ec2_iam_role_name" {
  description = "IAM role attached to the MeetHub EC2 instance"
  value       = aws_iam_role.ec2.name
}

output "ec2_instance_profile_name" {
  description = "IAM instance profile attached to EC2"
  value       = aws_iam_instance_profile.ec2.name
}

output "vpc_id" {
  description = "MeetHub VPC ID"
  value       = aws_vpc.main.id
}

output "public_subnet_id" {
  description = "MeetHub public subnet ID"
  value       = aws_subnet.public.id
}

output "security_group_id" {
  description = "MeetHub EC2 security group ID"
  value       = aws_security_group.app.id
}
output "ec2_instance_id" {
  description = "MeetHub EC2 instance ID"
  value       = aws_instance.app.id
}

output "ec2_public_ip" {
  description = "MeetHub EC2 public IP"
  value       = aws_instance.app.public_ip
}

output "ec2_public_dns" {
  description = "MeetHub EC2 public DNS"
  value       = aws_instance.app.public_dns
}
