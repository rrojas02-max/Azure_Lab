targetScope = 'resourceGroup'

@description('Location for all NSG resources.')
param location string = resourceGroup().location

@description('Prefix used for naming NSGs.')
param namePrefix string = 'NetworkWatcherDemo'

@description('NSG name suffixes (change if you want different naming).')
param appNsgSuffix string = 'nsg-app'
param webNsgSuffix string = 'nsg-web'
param VMNsgSuffix string = 'nsg-vm'

@description('Tags to apply to NSGs.')
param tags object = {
  environment: 'demo'
  project: 'network-watcherdemo'
}

@description('Set to true to add example inbound rules (RDP/SSH). Keep false for safest default.')
param addExampleInboundRules bool = false
param addVmSpecificRules bool = true

@description('Optional source IP/CIDR allowed for management access when addExampleInboundRules=true. Example: "203.0.113.10/32"')
param adminSourceCidr string = '0.0.0.0/0'

// Build NSG names
var appNsgName = '${namePrefix}-${appNsgSuffix}'
var webNsgName = '${namePrefix}-${webNsgSuffix}'
var vmNsgName = '${namePrefix}-${VMNsgSuffix}'

// ----------------------
// NSG for subnet-app
// ----------------------
resource nsgApp 'Microsoft.Network/networkSecurityGroups@2024-05-01' = {
  name: appNsgName
  location: location
  tags: tags
  properties: {
    securityRules: addExampleInboundRules ? [
      // Example: allow RDP (Windows) from adminSourceCidr
      {
        name: 'Allow-RDP-From-Admin'
        properties: {
          priority: 100
          direction: 'Inbound'
          access: 'Allow'
          protocol: 'Tcp'
          sourcePortRange: '*'
          destinationPortRange: '3389'
          sourceAddressPrefix: adminSourceCidr
          destinationAddressPrefix: '*'
        }
      }
      // Example: allow SSH (Linux) from adminSourceCidr
      {
        name: 'Allow-SSH-From-Admin'
        properties: {
          priority: 110
          direction: 'Inbound'
          access: 'Allow'
          protocol: 'Tcp'
          sourcePortRange: '*'
          destinationPortRange: '22'
          sourceAddressPrefix: adminSourceCidr
          destinationAddressPrefix: '*'
        }
      }
    ] : []
  }
}

// ----------------------
// NSG for subnet-web
// ----------------------
resource nsgWeb 'Microsoft.Network/networkSecurityGroups@2024-05-01' = {
  name: webNsgName
  location: location
  tags: tags
  properties: {
    securityRules: addExampleInboundRules ? [
      // Example: allow HTTP
      {
        name: 'Allow-HTTP'
        properties: {
          priority: 100
          direction: 'Inbound'
          access: 'Allow'
          protocol: 'Tcp'
          sourcePortRange: '*'
          destinationPortRange: '80'
          sourceAddressPrefix: '*'
          destinationAddressPrefix: '*'
        }
      }
      // Example: allow HTTPS
      {
        name: 'Allow-HTTPS'
        properties: {
          priority: 110
          direction: 'Inbound'
          access: 'Allow'
          protocol: 'Tcp'
          sourcePortRange: '*'
          destinationPortRange: '443'
          sourceAddressPrefix: '*'
          destinationAddressPrefix: '*'
        }
      }
    ] : []
  }
}
// -----------------------
// NSG for Subnet-VM
//-----------------------
resource nsgVM 'Microsoft.Network/networkSecurityGroups@2024-05-01' = {
  name: vmNsgName
  location: location
  tags: tags
  properties: {
    securityRules: addVmSpecificRules ? [
      // Block HTTPS connection
      {
        name: 'Deny-HTTPS-Outbound'
        properties: {
          priority: 100
          direction: 'outbound'
          access: 'Deny'
          protocol: 'Tcp'
          sourcePortRange: '*'
          destinationPortRange: '443'
          sourceAddressPrefix: '*'
          destinationAddressPrefix: '*'
        }
      }
      // Example: allow SSH (Linux) from adminSourceCidr
      {
        name: 'Allow-SSH-From-Admin'
        properties: {
          priority: 110
          direction: 'Inbound'
          access: 'Allow'
          protocol: 'Tcp'
          sourcePortRange: '*'
          destinationPortRange: '22'
          sourceAddressPrefix: adminSourceCidr
          destinationAddressPrefix: '*'
        }
      }
    ] : []
  }
}
// Outputs (used later to associate NSGs to subnets or NICs)
output appNsgName string = nsgApp.name
output appNsgId string = nsgApp.id

output webNsgName string = nsgWeb.name
output webNsgId string = nsgWeb.id

output vmNsgName string = nsgVM.name
output vmNsgId string = nsgVM.id
