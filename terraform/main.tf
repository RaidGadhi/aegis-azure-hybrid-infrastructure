terraform {
  required_version = ">= 1.8, < 2.0"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.44"
    }
  }
}
provider "azurerm" {
  features {}
  resource_provider_registrations = "none"
}
locals {
  tags = { Project = "AEGIS", Environment = "lab", DataClass = "synthetic" }
}
resource "azurerm_resource_group" "lab" {
  name     = "rg-${var.prefix}"
  location = var.location
  tags     = local.tags
}
resource "azurerm_log_analytics_workspace" "lab" {
  name                = "law-${var.prefix}"
  location            = azurerm_resource_group.lab.location
  resource_group_name = azurerm_resource_group.lab.name
  sku                 = "PerGB2018"
  retention_in_days   = 30
  daily_quota_gb      = 0.1
  tags                = local.tags
}
resource "azurerm_monitor_data_collection_rule" "linux" {
  name                = "dcr-${var.prefix}-linux"
  resource_group_name = azurerm_resource_group.lab.name
  location            = azurerm_resource_group.lab.location
  kind                = "Linux"
  tags                = local.tags
  destinations {
    log_analytics {
      name                  = "workspace"
      workspace_resource_id = azurerm_log_analytics_workspace.lab.id
    }
  }
  data_flow {
    streams      = ["Microsoft-Syslog", "Microsoft-Perf"]
    destinations = ["workspace"]
  }
  data_sources {
    syslog {
      name           = "aegis-syslog"
      streams        = ["Microsoft-Syslog"]
      facility_names = ["local0", "daemon"]
      log_levels     = ["Info", "Notice", "Warning", "Error", "Critical", "Alert", "Emergency"]
    }
    performance_counter {
      name                          = "linux-perf"
      streams                       = ["Microsoft-Perf"]
      sampling_frequency_in_seconds = 60
      counter_specifiers = [
        "\\Processor(_Total)\\% Processor Time",
        "\\Memory(*)\\Available MBytes Memory",
        "\\Logical Disk(*)\\% Used Space"
      ]
    }
  }
}
resource "azurerm_monitor_action_group" "email" {
  count               = var.alert_email == "" ? 0 : 1
  name                = "ag-${var.prefix}"
  resource_group_name = azurerm_resource_group.lab.name
  short_name          = "aegis"
  email_receiver {
    name                    = "operator"
    email_address           = var.alert_email
    use_common_alert_schema = true
  }
  tags = local.tags
}
resource "azurerm_monitor_scheduled_query_rules_alert_v2" "heartbeat" {
  count               = var.alert_email == "" ? 0 : 1
  name                = "alert-${var.prefix}-heartbeat"
  resource_group_name = azurerm_resource_group.lab.name
  location            = azurerm_resource_group.lab.location
  scopes              = [azurerm_log_analytics_workspace.lab.id]
  evaluation_frequency = "PT5M"
  window_duration      = "PT15M"
  severity             = 2
  description          = "An expected lab node has not sent a recent AMA heartbeat."
  criteria {
    query = <<-KQL
      let expected = datatable(Computer:string) ["aegis-node1", "aegis-node2"];
      let recent = Heartbeat | where TimeGenerated > ago(10m) | extend Computer=tolower(tostring(split(Computer, '.')[0])) | summarize by Computer;
      expected | join kind=leftanti recent on Computer
    KQL
    time_aggregation_method = "Count"
    threshold               = 0
    operator                = "GreaterThan"
    failing_periods {
      minimum_failing_periods_to_trigger_alert = 1
      number_of_evaluation_periods             = 1
    }
  }
  action {
    action_groups = [azurerm_monitor_action_group.email[0].id]
  }
  skip_query_validation = true
  tags = local.tags
}
resource "azurerm_policy_definition" "project_tag" {
  name         = "${var.prefix}-arc-project-tag"
  policy_type  = "Custom"
  mode         = "Indexed"
  display_name = "AEGIS Arc resources should have a Project tag"
  policy_rule = jsonencode({
    if = { allOf = [
      { field = "type", equals = "Microsoft.HybridCompute/machines" },
      { field = "tags['Project']", notEquals = "AEGIS" }
    ] }
    then = { effect = "audit" }
  })
}
resource "azurerm_resource_group_policy_assignment" "project_tag" {
  name                 = "aegis-arc-tags"
  resource_group_id    = azurerm_resource_group.lab.id
  policy_definition_id = azurerm_policy_definition.project_tag.id
}
resource "azurerm_role_assignment" "reader" {
  count                = var.reader_object_id == "" ? 0 : 1
  scope                = azurerm_resource_group.lab.id
  role_definition_name = "Reader"
  principal_id         = var.reader_object_id
}
