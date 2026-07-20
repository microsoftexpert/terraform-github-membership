output "id" {
 description = "Membership ID, composed as `<organization>:<username>`. Primary cross-module reference."
 value = github_membership.this.id
}

output "username" {
 description = "The GitHub login of the organization member managed by this resource."
 value = github_membership.this.username
}

output "role" {
 description = "The organization role in effect for the member (`member` or `admin`)."
 value = github_membership.this.role
}

output "etag" {
 description = "Entity tag (ETag) representing the current state of the membership object."
 value = github_membership.this.etag
}
