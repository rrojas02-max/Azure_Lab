targetScope = 'resourceGroup'

@description('Location for VM resources.')
param location string = resourceGroup().location

@description('Prefix for naming.')
param namePrefix string = 'NetworkWatcherDemo'

@description('Subnet ID for VM1 NIC (subnet-app).')
param subnet1Id string

@description('Subnet ID for VM2 NIC (subnet-web).')
param subnet2Id string

@description('VM admin username.')
param adminUsername string = 'azureuser'

@secure()
@description('VM admin password (Windows) OR SSH password (Linux if password auth enabled).')
param adminPassword string

@allowed([
  'Windows'
  'Linux'
])
@description('Choose OS type for both VMs.')
param osType string = 'Windows'

@description('VM size for both VMs.')
param vmSize string = 'Standard_B2s'

@description('Tags to apply.')
param tags object = {}

@description('NSG ID to associate with VM3 (in subnet-web).')
param vmNsgId string

var vm1Name = '${namePrefix}-vm1'
var vm2Name = '${namePrefix}-vm2'
var vm3Name = '${namePrefix}-vm3'
var nic1Name = '${namePrefix}-nic1'
var nic2Name = '${namePrefix}-nic2'
var nic3Name = '${namePrefix}-nic3'

// NIC for VM1 (in subnet1)
resource nic1 'Microsoft.Network/networkInterfaces@2024-05-01' = {
  name: nic1Name
  location: location
  tags: tags
  properties: {
    ipConfigurations: [
      {
        name: 'ipconfig1'
        properties: {
          privateIPAllocationMethod: 'Dynamic'
          subnet: {
            id: subnet1Id
          }
        }
      }
    ]
  }
}

// NIC for VM2 (in subnet2)
resource nic2 'Microsoft.Network/networkInterfaces@2024-05-01' = {
  name: nic2Name
  location: location
  tags: tags
  properties: {
    ipConfigurations: [
      {
        name: 'ipconfig1'
        properties: {
          privateIPAllocationMethod: 'Dynamic'
          subnet: {
            id: subnet2Id
          }
        }
      }
    ]
  }
}
// NIC for VM3 (in subnet2)
resource nic3 'Microsoft.Network/networkInterfaces@2024-05-01' = {
  name: nic3Name
  location: location
  tags: tags
  properties: {
    networkSecurityGroup: {
      id: vmNsgId
    }
    ipConfigurations: [
      {
        name: 'ipconfig1'
        properties: {
          privateIPAllocationMethod: 'Dynamic'
          subnet: {
            id: subnet2Id
          }
        }
      }
    ]
  }
}

// Pick image based on OS type
var imageReference = osType == 'Windows'
  ? {
      publisher: 'MicrosoftWindowsServer'
      offer: 'WindowsServer'
      sku: '2022-datacenter'
      version: 'latest'
    }
  : {
      publisher: 'Canonical'
      offer: '0001-com-ubuntu-server-jammy'
      sku: '22_04-lts'
      version: 'latest'
    }

// VM1
resource vm1 'Microsoft.Compute/virtualMachines@2024-03-01' = {
  name: vm1Name
  location: location
  tags: tags
  properties: {
    hardwareProfile: {
      vmSize: vmSize
    }
    osProfile: {
      computerName: take (vm1Name, 15)
      adminUsername: adminUsername
      adminPassword: adminPassword
      linuxConfiguration: osType == 'Linux' ? {
        disablePasswordAuthentication: false
      } : null
    }
    storageProfile: {
      imageReference: imageReference
      osDisk: {
        createOption: 'FromImage'
        managedDisk: {
          storageAccountType: 'Standard_LRS'
        }
      }
    }
    networkProfile: {
      networkInterfaces: [
        {
          id: nic1.id
        }
      ]
    }
  }
}

// VM2
resource vm2 'Microsoft.Compute/virtualMachines@2024-03-01' = {
  name: vm2Name
  location: location
  tags: tags
  properties: {
    hardwareProfile: {
      vmSize: vmSize
    }
    osProfile: {
      computerName: take (vm2Name, 15)
      adminUsername: adminUsername
      adminPassword: adminPassword
      linuxConfiguration: osType == 'Linux' ? {
        disablePasswordAuthentication: false
      } : null
    }
    storageProfile: {
      imageReference: imageReference
      osDisk: {
        createOption: 'FromImage'
        managedDisk: {
          storageAccountType: 'Standard_LRS'
        }
      }
    }
    networkProfile: {
      networkInterfaces: [
        {
          id: nic2.id
        }
      ]
    }
  }
}
// VM3
resource vm3 'Microsoft.Compute/virtualMachines@2024-03-01' = {
  name: vm3Name
  location: location
  tags: tags
  properties: {
    hardwareProfile: {
      vmSize: vmSize
    }
    osProfile: {
      computerName: take (vm3Name, 15)
      adminUsername: adminUsername
      adminPassword: adminPassword
      linuxConfiguration: osType == 'Linux' ? {
        disablePasswordAuthentication: false
      } : null
    }
    storageProfile: {
      imageReference: imageReference
      osDisk: {
        createOption: 'FromImage'
        managedDisk: {
          storageAccountType: 'Standard_LRS'
        }
      }
    }
    networkProfile: {
      networkInterfaces: [
        {
          id: nic3.id
        }
      ]

      }
    }
  }
output vm1Name string = vm1.name
output vm2Name string = vm2.name
output vm3Name string = vm3.name
output nic1Id string = nic1.id
output nic2Id string = nic2.id
output nic3Id string = nic3.id
