variable "username" {
 description = <<-EOT
 The GitHub handle of the user to add to the organization. When this resource
 is applied an organization invitation is sent to the user; when destroyed the
 invitation is cancelled or the user is removed (see `downgrade_on_destroy`).

 The membership ID is composed as `<organization>:<username>`, so the target
 organization is supplied by the provider (`owner` / `GITHUB_OWNER`), never by
 this module.

 This value is the resource key — changing it re-targets the membership to a
 different user (the prior user is left in place; manage them with their own
 resource). The provider does not mark `username` ForceNew.
 EOT
 type = string

 validation {
 condition = length(trimspace(var.username)) > 0
 error_message = "username must be a non-empty GitHub login."
 }
}

variable "role" {
 description = <<-EOT
 The role the user holds within the organization. One of:

 - "member" — standard organization member (least privilege; the default).
 - "admin" — organization owner (full administrative control; maps to the
 "Owner" role in the GitHub UI). Grant only with explicit intent.

 Defaults to "member" so a membership is never accidentally provisioned with
 owner-level privileges.
 EOT
 type = string
 default = "member"

 validation {
 condition = contains(["member", "admin"], var.role)
 error_message = "role must be one of: member, admin."
 }
}

variable "downgrade_on_destroy" {
 description = <<-EOT
 Controls what happens to the user when this resource is destroyed.

 - false (default) — the user is fully removed from the organization (or the
 pending invitation is cancelled). The clean, complete
 off-boarding behaviour.
 - true — the user is NOT removed; their role is instead downgraded
 to "member". Use only when Terraform should relinquish
 management of an owner without ejecting them from the org.
 EOT
 type = bool
 default = false
}
