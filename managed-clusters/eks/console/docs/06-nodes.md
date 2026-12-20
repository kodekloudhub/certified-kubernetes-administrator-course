# Add Cluster Nodes

Now we will add some *unmanaged* nodes to the cluster. AWS Playground does not support managed node groups.

1. Create an SSH keypair for the nodes to use
    1. Navigate to the EC2 console by typing `ec2` in the search box at the top, and then selecting it from the list.
    1. Scroll down the menu on the left until you see `Key Pairs`, then click that to enter the key pairs console.
    1. Click the black `Create key pair` button at the top right
    1. Fill out the form using `node-key-pair` as name, `RSA` as key pair type and `.pem` as private key format

        ![](../images/06-key-pair.png)

    1. Press the `Create key pair` button

1. Make sure the cluster status is `Active` before continuing. The CloudFormation form looks up the cluster's security group when it opens, and that group does not exist until the cluster is nearly ready.

1. Gather the cluster details that the node template needs. Leave this browser tab on the cluster page, and do the CloudFormation steps below in a new tab so you can copy between them.
    1. Navigate to the EKS console and click on `demo-eks`.
    1. In the `Cluster info` panel, find `API server endpoint` and `Certificate authority`. Each has a copy icon next to it that copies the value to the clipboard.

        ![](../images/06-cluster-info.png)

    1. Scroll down to the `Networking` panel on the `Configuration` tab. Note the `Service IPv4 range` (usually `10.100.0.0/16`) and the `Cluster security group` ID.

        ![](../images/06-cluster-networking.png)

1. Navigate to the CloudFormation console, again using the search box. CloudFormation is AWS's native Infrastructure as Code, and we will use a pre-prepared template to define worker nodes.
    1. Press the black `Create stack` button
    1. Select Choose an existing template from Amazon S3 URL and use the following URL: `https://s3.us-west-2.amazonaws.com/amazon-eks/cloudformation/2025-11-26/amazon-eks-nodegroup.yaml`

        ![](../images/06-create-stack.png)

    1. Scroll to end of page and press `Next`

1. Now we fill in the parameters required to deploy the nodes
    1. `Stack Name`: `eks-cluster-stack`
    1. `ClusterName`: `demo-eks`
    1. `ClusterControlPlaneSecurityGroup`: Click in the box and select the one with a name that contains `eks-cluster-sg`. Its ID matches the `Cluster security group` in the cluster's Networking panel.
    1. `ApiServerEndpoint`: click the copy icon next to `API server endpoint` on the cluster page, and paste it here.
    1. `CertificateAuthorityData`: click the copy icon next to `Certificate authority` on the cluster page, and paste it here.
    1. `ServiceCidr`: the `Service IPv4 range` from the cluster's Networking panel, e.g. `10.100.0.0/16`

        These three values are required. If they are left blank the stack still creates the instances, but they cannot join the cluster.

        ![](../images/06-params-cluster.png)

    1. `NodeGroupName`: `eks-demo-node`
    1. `NodeImageIdSSMParam`: change the version number in the middle of the value to the cluster's Kubernetes version, shown in the `Cluster info` panel. For example, for 1.37 it should read `/aws/service/eks/optimized-ami/1.37/amazon-linux-2023/x86_64/standard/recommended/image_id`
    1. `KeyName`: (you will likely need to scroll down to find this) - `node-key-pair` as created above.
    1. `VpcId`: Click in the box and select the only entry that is there
    1. `Subnets`. Sadly the drop-list does not show the AZ of the nets so it is fiddly to determine which ones to select
        1. Open the [subnets console](https://us-east-1.console.aws.amazon.com/vpcconsole/home?region=us-east-1#subnets:) in another browser tab or window.
        1. Click on each subnet to view its information in the lower pane.
        1. Note the IPv4 CIDR for the ones that are in the subnets you selected when configuring cluster networking.

            ![](../images/06-subnets.png)

        1. Choose these subnets back in the cloudformation console

            ![](../images/06-subnets-2.png)

    1. Leave other settings as defaults

1. Press `Next`
1. Now you are on the final screen. Scroll to the end and check the acknowledge box, then press `Submit`

    ![](../images/06-iam-ack.png)

1. Wait for stack creation to complete which will take a few minutes. You may need to press the Refresh button a few times until it gets to `CREATE COMPLETE`

    ![](../images/06-stack-complete.png)

1. The nodes join the cluster automatically. Return to the terminal where you set up kubectl in the [Create Cluster](./05-create-cluster.md) step (the *lab* terminal if this is a lab or KKE task) and watch for them. It will take a minute or so for all 3 nodes to show as `Ready`. Press `CTRL-C` to stop watching.

    ```
    kubectl get nodes --watch
    ```

Congratulations! Your cluster is now up and you can create resources.

Prev: [Create Cluster](./05-create-cluster.md)<br/>
Next: [Accessing Node Port services](./07-node-port.md)

