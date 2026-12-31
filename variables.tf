variable "machine_learning_compute_clusters" {
  description = <<EOT
Map of machine_learning_compute_clusters, attributes below
Required:
    - location
    - machine_learning_workspace_id
    - name
    - vm_priority
    - vm_size
    - scale_settings (block):
        - max_node_count (required)
        - min_node_count (required)
        - scale_down_nodes_after_idle_duration (required)
Optional:
    - description
    - local_auth_enabled
    - node_public_ip_enabled
    - ssh_public_access_enabled
    - subnet_resource_id
    - tags
    - identity (block):
        - identity_ids (optional)
        - type (required)
    - ssh (block):
        - admin_password (optional)
        - admin_username (required)
        - key_value (optional)
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    location                      = string
    machine_learning_workspace_id = string
    name                          = string
    vm_priority                   = string
    vm_size                       = string
    description                   = optional(string)
    local_auth_enabled            = optional(bool)
    node_public_ip_enabled        = optional(bool)
    ssh_public_access_enabled     = optional(bool)
    subnet_resource_id            = optional(string)
    tags                          = optional(map(string))
    scale_settings = object({
      max_node_count                       = number
      min_node_count                       = number
      scale_down_nodes_after_idle_duration = string
    })
    identity = optional(object({
      identity_ids = optional(set(string))
      type         = string
    }))
    ssh = optional(object({
      admin_password = optional(string)
      admin_username = string
      key_value      = optional(string)
    }))
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.machine_learning_compute_clusters : (
        can(regex("^[a-zA-Z][a-zA-Z0-9-]{1,30}[a-zA-Z0-9]$", v.name))
      )
    ])
    error_message = "must be between 3 and 32 characters, may only include alphanumeric characters and '-' and must start with a letter, end with a letter or digit"
  }
  validation {
    condition = alltrue([
      for k, v in var.machine_learning_compute_clusters : (
        length(trimspace(v.location)) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.machine_learning_compute_clusters : (
        contains(["Dedicated", "LowPriority"], v.vm_priority)
      )
    ])
    error_message = "must be one of: \"Dedicated\", \"LowPriority\""
  }
  validation {
    condition = alltrue([
      for k, v in var.machine_learning_compute_clusters : (
        v.identity == null || (contains(["UserAssigned", "SystemAssigned", "SystemAssigned, UserAssigned"], v.identity.type))
      )
    ])
    error_message = "must be one of: \"UserAssigned\", \"SystemAssigned\", \"SystemAssigned, UserAssigned\""
  }
  validation {
    condition = alltrue([
      for k, v in var.machine_learning_compute_clusters : (
        v.identity == null || (v.identity.identity_ids == null || (alltrue([for x in v.identity.identity_ids : can(regex("^(/[^/]+/[^/]+)+$", x))])))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.machine_learning_compute_clusters : (
        v.tags == null || (length(v.tags) <= 50)
      )
    ])
    error_message = "[from tags.Validate: invalid when len(value) > 50]"
  }
  # Note: 3 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

