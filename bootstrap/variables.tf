variable "region" {
  type    = string
  default = "ap-southeast-2"
}

variable "project" {
  type    = string
  default = "should-i-fish-there"
}

variable "github_owner" {
  type    = string
  default = "deefadamo"
}

variable "github_repo" {
  type    = string
  default = "should-i-fish-there"
}

# Must match the `environment:` name used by the deploy job in GitHub Actions.
variable "deploy_environment" {
  type    = string
  default = "prod"
}
