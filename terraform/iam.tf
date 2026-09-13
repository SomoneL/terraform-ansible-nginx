# ---------------------------------------------------------------------------
# IAM: instance role + instance profile
#
# The EC2 instance carries no long-lived access keys. It assumes a role via an
# instance profile and gets temporary credentials from the metadata service.
# Ansible proves this works by running `aws s3 cp` on the box with no
# credentials configured anywhere.
# ---------------------------------------------------------------------------

data "aws_iam_policy_document" "ec2_assume_role" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "web" {
  name               = "${var.project_name}-ec2-role"
  assume_role_policy = data.aws_iam_policy_document.ec2_assume_role.json
}

# Least privilege: this role can touch exactly one bucket, and nothing else.
data "aws_iam_policy_document" "s3_access" {
  statement {
    sid       = "ListOwnBucket"
    effect    = "Allow"
    actions   = ["s3:ListBucket", "s3:GetBucketLocation"]
    resources = [aws_s3_bucket.assets.arn]
  }

  statement {
    sid    = "ReadWriteOwnObjects"
    effect = "Allow"
    actions = [
      "s3:GetObject",
      "s3:PutObject",
      "s3:DeleteObject",
    ]
    resources = ["${aws_s3_bucket.assets.arn}/*"]
  }
}

resource "aws_iam_policy" "s3_access" {
  name        = "${var.project_name}-s3-access"
  description = "Read/write access limited to the project asset bucket"
  policy      = data.aws_iam_policy_document.s3_access.json
}

resource "aws_iam_role_policy_attachment" "s3_access" {
  role       = aws_iam_role.web.name
  policy_arn = aws_iam_policy.s3_access.arn
}

# AWS-managed policy that lets Session Manager reach the box. This is the
# break-glass path if SSH ever fails (wrong IP in the SG, lost key, etc.).
resource "aws_iam_role_policy_attachment" "ssm" {
  role       = aws_iam_role.web.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_instance_profile" "web" {
  name = "${var.project_name}-ec2-profile"
  role = aws_iam_role.web.name
}
