# Latest Amazon Linux 2023 AMI, published by AWS
data "aws_ssm_parameter" "al2023" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}

resource "aws_instance" "demo" {
  ami           = data.aws_ssm_parameter.al2023.insecure_value
  instance_type = "t3.micro"

  # Do not change Name: the IAM policy only allows managing instances with this tag
  tags = {
    Name = "terraform-github-actions"
  }

  # A newer AMI release must not replace the running instance
  lifecycle {
    ignore_changes = [ami]
  }
}
