targetScope = 'resourceGroup'

@description('Location for all network resources.')
param location string = resourceGroup().location

@description('Prefix used for naming network resources.')
param namePrefix string = 'NetworkWatcherDemo'

@description('VNet address space (CIDR).')
param vnetAddressSpace string = '10.10.0.0/16'

@description('Subnet 1 name.')
param subnet1Name string = 'subnet-app'

@description('Subnet 1 address prefix (CIDR).')
param subnet1Prefix string = '10.10.1.0/24'

@description('Subnet 2 name.')
param subnet2Name string = 'subnet-web'

@description('Subnet 2 address prefix (CIDR).')
param subnet2Prefix string = '10.10.2.0/24'

@description('Tags to apply to resources.')
param tags object = {
  environment: 'demo'
  project: 'NetworkWatcherDemo' 
}

@description('NSG ID for subnet-app')
param appNsgId string

@description('NSG ID for subnet-web')
param webNsgId string

var vnetName = '${namePrefix}-vnet'

resource vnet 'Microsoft.Network/virtualNetworks@2024-05-01' = {
  name: vnetName
  location: location
  tags: tags
  properties: {
    addressSpace: {
      addressPrefixes: [
        vnetAddressSpace
      ]
    }
    subnets: [
      {
        name: subnet1Name
        properties: {
          addressPrefix: subnet1Prefix
          networkSecurityGroup: {
            id: appNsgId
          }
        }
      }
      {
        name: subnet2Name
        properties: {
          addressPrefix: subnet2Prefix
          networkSecurityGroup: {
            id: webNsgId
          }
        }
      }
    ]
  }
}

output vnetName string = vnet.name
output vnetId string = vnet.id

// IMPORTANT: This is the correct way to output subnet IDs when subnets are defined inline
output subnet1Id string = resourceId('Microsoft.Network/virtualNetworks/subnets', vnet.name, subnet1Name)
output subnet2Id string = resourceId('Microsoft.Network/virtualNetworks/subnets', vnet.name, subnet2Name)
