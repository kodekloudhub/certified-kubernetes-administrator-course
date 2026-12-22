# Connect to Cluster

We will connect to the cluster using the Azure Cloud Shell.

![image](../images/09-connect.png)

When you click on **Connect**, it will pop up a window to the right. Click on the **Open Cloud Shell** link

1. At the popup that opens, select `Bash`
1. At the **Getting started** popup, select the following
    * No storage account required
    * Subscription - select from the drop-down. There should be only one choice, something like `azurekmlprod`
    * Press `Apply`

    ![image](../images/09a-cloudshell-storage.png)

The cloud shell window will open at the bottom of your browser window and will automatically run the two commands that are required to set up cluster connectivity.

![image](../images/09c-cloudshell.png)

Now you can run commands against the cluster, and you're done!

```text
kk_lab_user_main-44d3b4b97eb44ae [ ~ ]$ kubectl get nodes
NAME                                STATUS   ROLES    AGE     VERSION
aks-agentpool-31487553-vmss000000   Ready    <none>   3m28s   v1.36.6
aks-agentpool-31487553-vmss000001   Ready    <none>   3m31s   v1.36.6
kk_lab_user_main-44d3b4b97eb44ae [ ~ ]$ kubectl run nginx --image=nginx
pod/nginx created
kk_lab_user_main-44d3b4b97eb44ae [ ~ ]$ kubectl get pods
NAME    READY   STATUS    RESTARTS   AGE
nginx   1/1     Running   0          16s
kk_lab_user_main-44d3b4b97eb44ae [ ~ ]$
```

The Cloud Shell session has no storage, so files you create in it are lost when it closes. This doesn't affect the cluster. If you close Cloud Shell, open it again from **Connect**.
