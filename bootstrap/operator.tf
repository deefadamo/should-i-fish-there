# Some services use KMS with the caller's permissions (ACM and CloudFront
# certificates, for example), and AWS refuses that for "aws login" credentials.
# Assuming this role gives Terraform ordinary role credentials instead.
#
# It adds no privilege: only the owner's existing full-access role can assume it.
data "aws_iam_role" "owner" {
  name = "AccountFullAccessRole"
}

data "aws_iam_policy_document" "operator_trust" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type        = "AWS"
      identifiers = [data.aws_iam_role.owner.arn]
    }
  }
}

resource "aws_iam_role" "operator" {
  name                 = "${var.project}-operator"
  description          = "Manual Terraform applies by the account owner"
  assume_role_policy   = data.aws_iam_policy_document.operator_trust.json
  max_session_duration = 3600
}

resource "aws_iam_role_policy_attachment" "operator_admin" {
  #checkov:skip=CKV_AWS_274:Same access the owner already has, and only the owner can assume it
  role       = aws_iam_role.operator.name
  policy_arn = "arn:aws:iam::aws:policy/AdministratorAccess"
}
