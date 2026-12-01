output "resource_group" {
  value = azurerm_resource_group.lab.name
}
output "location" {
  value = azurerm_resource_group.lab.location
}
output "workspace_id" {
  value = azurerm_log_analytics_workspace.lab.workspace_id
}
output "workspace_resource_id" {
  value = azurerm_log_analytics_workspace.lab.id
}
output "dcr_id" {
  value = azurerm_monitor_data_collection_rule.linux.id
}
