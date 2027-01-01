# EKS cluster using eksctl

Last updated: January 2027

Create an EKS cluster in the KodeKloud AWS Playground using [eksctl](https://docs.aws.amazon.com/eks/latest/eksctl/what-is-eksctl.html). It is much quicker to do than the [console build](../console/README.md), but the default `eksctl create cluster` command does not work due to policy restrictions in the playground. The configuration file below works within them:

* It uses a cluster role that you create first. This *must* be named `eksClusterRole`.
* It uses self-managed nodes (`nodeGroups`). The playground does not permit managed node groups (`managedNodeGroups`).

**IMPORTANT**: if you are building the cluster as part of a lab or KKE task, you must enter all the following commands at the *lab* terminal, not CloudShell, or the grader will not be able to connect to your cluster.

## Create the cluster

1. Start a playground and sign in to the console by following [these instructions](../console/docs/01-sign-in.md), then return to this page. Ensure the region is `us-east-1`.

1. Open CloudShell by pressing its button in the bar at the bottom left of the console, and wait for the prompt.

1. Install `eksctl`

    ```bash
    curl -sSL https://github.com/eksctl-io/eksctl/releases/latest/download/eksctl_Linux_amd64.tar.gz | tar xz -C /tmp
    sudo mv /tmp/eksctl /usr/local/bin
    eksctl version
    ```

1. Create the cluster role

    ```bash
    aws iam create-role --role-name eksClusterRole --assume-role-policy-document \
      '{"Version":"2012-10-17","Statement":[{"Effect":"Allow","Principal":{"Service":"eks.amazonaws.com"},"Action":"sts:AssumeRole"}]}'

    aws iam attach-role-policy --role-name eksClusterRole \
      --policy-arn arn:aws:iam::aws:policy/AmazonEKSClusterPolicy
    ```

1. Create the configuration file. The first command gets your account ID, which is used in the role's ARN.

    ```bash
    ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)

    cat > cluster.yaml <<EOF
    apiVersion: eksctl.io/v1alpha5
    kind: ClusterConfig
    metadata:
      name: demo-eks
      region: us-east-1
    iam:
      serviceRoleARN: arn:aws:iam::${ACCOUNT_ID}:role/eksClusterRole
    autoModeConfig:
      enabled: false
    vpc:
      nat:
        gateway: Disable
    nodeGroups:
      - name: workers
        instanceType: t3.medium
        desiredCapacity: 2
        minSize: 2
        maxSize: 3
        volumeSize: 20
    EOF
    ```

    Do not add `withAddonPolicies` to the node group, as the playground does not permit the inline IAM policies it creates.

1. Create the cluster. This will take about 15 minutes, so go and make a cup of tea!

    ```bash
    eksctl create cluster -f cluster.yaml
    ```

    You will see a warning that permissions for the `vpc-cni` addon cannot be configured because OIDC is disabled. You can ignore it. The nodes' own role has the permissions it needs.

1. `eksctl` also sets up `kubectl` for you. Check that both nodes are `Ready`

    ```bash
    kubectl get nodes
    ```

Congratulations! Your cluster is now up and you can create resources.

To reach NodePort services from your browser, follow [Accessing Node Port services](../console/docs/07-node-port.md). The security group to edit is the one with a name that begins `eksctl-demo-eks-nodegroup-workers-SG`.

## Delete the cluster

You don't need to do this if you have finished with the playground, as everything is removed when it ends. To delete the cluster and keep using the playground, follow these steps in order.

1. Delete the nodes. **This command is expected to fail** after about 3 minutes with `failed to delete cluster with nodegroup(s)`, because the playground does not permit deletion of the EKS access entry for the nodes. Wait for it to finish.

    ```bash
    eksctl delete cluster --name demo-eks --region us-east-1 --wait --disable-nodegroup-eviction
    ```

    Without `--disable-nodegroup-eviction` the command gets stuck, as there are no other nodes for the CoreDNS and metrics-server pods to move to.

1. Delete what remains of the node group's CloudFormation stack, skipping the access entry

    ```bash
    aws cloudformation delete-stack --region us-east-1 \
      --stack-name eksctl-demo-eks-nodegroup-workers --retain-resources AccessEntry

    aws cloudformation wait stack-delete-complete --region us-east-1 \
      --stack-name eksctl-demo-eks-nodegroup-workers
    ```

1. Run the first command again. This time it deletes the control plane and the VPC, and finishes with `all cluster resources were deleted`.

    ```bash
    eksctl delete cluster --name demo-eks --region us-east-1 --wait --disable-nodegroup-eviction
    ```

The `eksClusterRole` role is not deleted, so you can skip creating it if you build the cluster again in the same playground.
