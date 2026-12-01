variable "prefix" {
  type        = string
  description = "Unique lab suffix; lowercase letters, numbers and hyphens."
  default     = "aegis-lab"
  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{2,30}$", var.prefix))
    error_message = "Use 3-31 lowercase letters, digits or hyphens, starting with a letter."
  }
}
variable "location" {
  type        = string
  default     = "uaenorth"
  description = "Verify Arc and Monitor support and data residency before deployment."
}
variable "alert_email" {
  type        = string
  default     = ""
  description = "Optional operator email; nonempty enables billable alert evaluation."
}
variable "reader_object_id" {
  type        = string
  default     = ""
  description = "Optional Entra principal object ID, not application ID."
}
