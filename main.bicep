targetScope = 'resourceGroup'

@description('Deployment location')
param location string = 'West US 2'

@description('Prefix for naming')
param namePrefix string = 'NetworkWatcherDemo'

@description('Tags applied to resources')
param tags object = {
  environment: 'demo'
  project: 'NetworkWatcherDemo'
}

@secure()
param adminPassword string

module nsg './nsg.bicep' = {
  name: 'nsgDeploy'
  params: {
    location: location
    namePrefix: namePrefix
    tags: tags
  }
}

module network './network.bicep' = {
  name: 'networkDeploy'
  params: {
    location: location
    namePrefix: namePrefix
    tags: tags
    appNsgId: nsg.outputs.appNsgId
    webNsgId: nsg.outputs.webNsgId
  }
}

module vm './vm.bicep' = {
  name: 'vmDeploy'
  params: {
    location: location
    namePrefix: namePrefix
    tags: tags
    subnet1Id: network.outputs.subnet1Id
    subnet2Id: network.outputs.subnet2Id
    adminUsername: 'azureuser'
    adminPassword: adminPassword
    osType: 'Windows' // or 'Linux'
    vmSize: 'Standard_B2s'
    vmNsgId: nsg.outputs.vmNsgId
  }
}
