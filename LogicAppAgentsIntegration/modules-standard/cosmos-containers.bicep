// Creates Cosmos DB containers for AI Foundry agents

@description('Name of the Cosmos DB account')
param cosmosAccountName string

@description('Project workspace ID to use as prefix for container names')
param projectWorkspaceId string

// Extract just the project name from the full resource ID
var projectName = last(split(projectWorkspaceId, '/'))

var userThreadName = '${projectName}-thread-message-store'
var systemThreadName = '${projectName}-system-thread-message-store'
var entityStoreName = '${projectName}-agent-entity-store'

resource cosmosAccount 'Microsoft.DocumentDB/databaseAccounts@2024-11-15' existing = {
  name: cosmosAccountName
  scope: resourceGroup()
}

resource database 'Microsoft.DocumentDB/databaseAccounts/sqlDatabases@2024-11-15' existing = {
  parent: cosmosAccount
  name: 'enterprise_memory'
}

// Create user thread message store container
resource containerUserMessageStore 'Microsoft.DocumentDB/databaseAccounts/sqlDatabases/containers@2024-11-15' = {
  parent: database
  name: userThreadName
  properties: {
    resource: {
      id: userThreadName
      partitionKey: {
        paths: [
          '/id'
        ]
        kind: 'Hash'
      }
      indexingPolicy: {
        indexingMode: 'consistent'
        automatic: true
        includedPaths: [
          {
            path: '/*'
          }
        ]
      }
    }
    options: {
      throughput: 400
    }
  }
}

// Create system thread message store container
resource containerSystemMessageStore 'Microsoft.DocumentDB/databaseAccounts/sqlDatabases/containers@2024-11-15' = {
  parent: database
  name: systemThreadName
  properties: {
    resource: {
      id: systemThreadName
      partitionKey: {
        paths: [
          '/id'
        ]
        kind: 'Hash'
      }
      indexingPolicy: {
        indexingMode: 'consistent'
        automatic: true
        includedPaths: [
          {
            path: '/*'
          }
        ]
      }
    }
    options: {
      throughput: 400
    }
  }
}

// Create agent entity store container
resource containerEntityStore 'Microsoft.DocumentDB/databaseAccounts/sqlDatabases/containers@2024-11-15' = {
  parent: database
  name: entityStoreName
  properties: {
    resource: {
      id: entityStoreName
      partitionKey: {
        paths: [
          '/id'
        ]
        kind: 'Hash'
      }
      indexingPolicy: {
        indexingMode: 'consistent'
        automatic: true
        includedPaths: [
          {
            path: '/*'
          }
        ]
      }
    }
    options: {
      throughput: 400
    }
  }
}

output userThreadContainerName string = containerUserMessageStore.name
output systemThreadContainerName string = containerSystemMessageStore.name
output entityStoreContainerName string = containerEntityStore.name
