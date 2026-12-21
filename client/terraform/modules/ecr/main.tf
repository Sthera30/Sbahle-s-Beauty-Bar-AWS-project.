
# Here we are creating our ECR Repo
# This is the Repo we will be using to store our Docker image

resource "aws_ecr_repository" "this" {
  name                 = var.project
  image_tag_mutability = "MUTABLE"

  # When you push your image in the ECR Repo, ECR will scan the image for known security weaknesses
  image_scanning_configuration {
    scan_on_push = true
  }

  force_delete = true # we don't want our ECR to refuse to let our image go when we run terraform destroy

  tags = {
    Name = "${var.project}-ecr"
  }
}

# When Scanning Your Image
# ========================
# In the console open ECR => Repositories and click your repository
# Click an Image Tag
# Open the the Vulnerabilities tab (or look at the scan column in the image list)