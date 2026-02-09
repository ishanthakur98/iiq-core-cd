# IdentityIQ Kubernetes Manifests

This directory contains simple, non-templated Kubernetes manifest files converted from the Helm chart structure.

## Overview

The Helm chart has been converted into static Kubernetes manifest files for the production environment. All files use resolved values from `environments/production/values.yaml`.

## File Structure

### Pre-requisites
- Kubernetes 1.19+
- kubectl configured to access your cluster
- PersistentVolume provisioner configured (for storage)

### Deployment Order

Files are prefixed with numbers to indicate the recommended deployment order:

1. **00-mysql-configmap.yaml** - MySQL initialization ConfigMap
2. **01-mysql-secret.yaml** - MySQL credentials secret
3. **02-mysql-service.yaml** - MySQL service (headless for StatefulSet)
4. **03-mysql-statefulset.yaml** - MySQL database StatefulSet
5. **04-iiq-configmap.yaml** - IdentityIQ configuration (properties, server.xml, startup script)
6. **05-iiq-secret.yaml** - IdentityIQ credentials secret
7. **06-iiq-service.yaml** - IdentityIQ service (LoadBalancer)
8. **07-iiq-statefulset.yaml** - IdentityIQ application StatefulSet
9. **08-ingress.yaml** - Ingress configuration (disabled by default)

## Deployment Instructions

### Deploy All Manifests

```bash
kubectl apply -f manifests/
```

### Deploy in Specific Namespace

```bash
kubectl apply -f manifests/ -n identityiq
```

### Verify Deployment

```bash
# Check all resources
kubectl get all -n identityiq

# Check pods
kubectl get pods -n identityiq

# Check services
kubectl get svc -n identityiq

# Check PVCs
kubectl get pvc -n identityiq
```

### Monitor Deployment Progress

```bash
# Watch pod creation
kubectl get pods -n identityiq -w

# View logs
kubectl logs -n identityiq -f statefulset/statefull-iiq

# Describe pod for events
kubectl describe pod <pod-name> -n identityiq
```

## Configuration Details

### MySQL Configuration
- **Database**: MySQL 8.0
- **Root Password**: RootPassword123!
- **Databases Created**:
  - identityiq
  - identityiqah (access history)
  - identityiqPlugin
- **Storage**: 20Gi PersistentVolume
- **Resources**: 
  - Requests: 1 CPU, 2Gi Memory
  - Limits: 2 CPU, 4Gi Memory
- **Replicas**: 1 (StatefulSet)

### IdentityIQ Configuration
- **Image**: ghcr.io/ishanthakur98/iiq-artifacts/iiq:lat
- **Replicas**: 2 (StatefulSet)
- **JVM Heap**: -Xms2g -Xmx4g
- **Service Type**: LoadBalancer (port 8080)
- **Storage**: 10Gi PersistentVolume per pod
- **Resources**:
  - Requests: 2 CPU, 4Gi Memory
  - Limits: 4 CPU, 8Gi Memory
- **Health Checks**:
  - Liveness: 300s initial delay, 30s period
  - Readiness: 120s initial delay, 10s period
  - Endpoint: /identityiq/health

### Credentials

**MySQL Secret** (iiq-core-mysql-secret):
- mysql-root-password: RootPassword123!
- mysql-password: identityiq
- mysql-user: identityiq
- mysql-database: identityiq

**IdentityIQ Secret** (iiq-core-iiq-secret):
- db-username: identityiq
- db-password: IIQPassword123!
- iiq-admin-password: Admin123!
- jdbc-url: jdbc:mysql://iiq-core-mysql:3306/identityiq

## Important Notes

### Security Considerations

⚠️ **WARNING**: The credentials in this manifest are NOT secure for production use.

For production environments:
1. Use a secrets management solution (HashiCorp Vault, AWS Secrets Manager, etc.)
2. Use sealed secrets or external secrets operator
3. Never commit plain credentials to version control
4. Use separate credentials for each environment
5. Rotate credentials regularly

### Database Initialization

The MySQL ConfigMap contains basic initialization SQL. The full IdentityIQ database schema must be imported separately:

```bash
# After MySQL is running, import the full schema
kubectl exec -it <mysql-pod-name> -n identityiq -- mysql -u root -p < full-schema.sql
```

### Configuration Updates

To update configurations:

1. **Modify ConfigMaps**:
   ```bash
   kubectl apply -f 00-mysql-configmap.yaml
   kubectl apply -f 04-iiq-configmap.yaml
   ```

2. **Restart Pods** to pick up changes:
   ```bash
   kubectl rollout restart statefulset/statefull-iiq -n identityiq
   kubectl rollout restart statefulset/iiq-core-mysql -n identityiq
   ```

### Accessing IdentityIQ

Once deployed, access IdentityIQ via:

```bash
# Get LoadBalancer external IP
kubectl get svc iiq-core-iiq -n identityiq

# Access via browser
http://<external-ip>:8080/identityiq
```

### Persistent Data

- MySQL data is stored in PersistentVolumes
- Back up PersistentVolumes regularly
- To delete and recreate:
  ```bash
  kubectl delete statefulset iiq-core-mysql -n identityiq
  kubectl delete pvc mysql-data-iiq-core-mysql-0 -n identityiq
  kubectl apply -f 00-mysql-configmap.yaml -f 01-mysql-secret.yaml -f 02-mysql-service.yaml -f 03-mysql-statefulset.yaml
  ```

## Differences from Helm Chart

This conversion makes the following changes:

1. **No Templating**: All Helm template variables ({{ }}) have been resolved with production values
2. **Static Service Names**: Service names are hardcoded as iiq-core-mysql, iiq-core-iiq
3. **Release Name**: Fixed to "iiq-core" (derived from existing naming patterns)
4. **Values Integration**: All values from values.yaml are baked into manifests
5. **Ingress**: Currently disabled (edit 08-ingress.yaml to enable)

## Troubleshooting

### MySQL not starting
```bash
kubectl logs -n identityiq -f statefulset/iiq-core-mysql
```

### IdentityIQ not connecting to MySQL
- Verify MySQL is running: `kubectl get pods -n identityiq`
- Check logs: `kubectl logs -n identityiq -f statefulset/statefull-iiq`
- Verify credentials in secrets

### Storage Issues
```bash
kubectl get pvc -n identityiq
kubectl describe pvc mysql-data-iiq-core-mysql-0 -n identityiq
```

### Permission Issues
```bash
# Check pod security
kubectl get pods -n identityiq -o wide
kubectl logs iiq-core-iiq-0 -n identityiq | head -20
```

## Reverting to Helm

If you need to go back to using the original Helm chart:

```bash
# Delete all manifests
kubectl delete -f manifests/

# Re-install Helm chart
helm install iiq-core helm-charts/ -n identityiq -f environments/production/values.yaml
```

## Support

For issues related to:
- **Original Helm Chart**: Refer to helm-charts/ directory
- **IdentityIQ Configuration**: Refer to SailPoint IdentityIQ documentation
- **Kubernetes Deployment**: Refer to Kubernetes documentation

## Version Information

- **Helm Chart Version**: 1.0.0
- **IdentityIQ Version**: 8.5
- **Conversion Date**: 2026-02-09
- **Release Name**: iiq-core
- **Environment**: Production
