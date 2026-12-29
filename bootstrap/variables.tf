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

# Immutable GitHub IDs, embedded in the OIDC sub claim. Public, not secret.
variable "github_owner_id" {
  type    = string
  default = "129633843"
}

variable "github_repo_id" {
  type    = string
  default = "1501790492"
}

# Must match the `environment:` name used by the deploy job in GitHub Actions.
variable "deploy_environment" {
  type    = string
  default = "prod"
}
