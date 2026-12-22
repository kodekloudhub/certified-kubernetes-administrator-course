# Node Pools

1. Select **Node pools** from the tab strip at the top.

    ![image](../images/05-node-pools.png)

1. To comply with playground restrictions, we need to change some configuration. Click on the value in the **Node size** column of `agentpool`...

    ![image](../images/05a-node-pools.png)

1.  You are now in the **Update node pool** screen

    1. Under **Node size**, click on **Choose a size**

        ![image](../images/05b-node-pools.png)

        In the selection screen, type `D2s_v3` in the search box, expand **D-Series v3** and select `D2s_v3`

        ![image](../images/05c-node-pools.png)

        Press the `Select` button that appears at the bottom of the screen to return to **Update node pool**.

    1. Next to **Scale method** click the `Manual` radio button, then change **Node count** to `2`

        ![image](../images/05d-node-pools.png)

    1. Press the `Update` button at the bottom of the screen to complete pool configuration.


Next: [Networking](./06-networking.md)
