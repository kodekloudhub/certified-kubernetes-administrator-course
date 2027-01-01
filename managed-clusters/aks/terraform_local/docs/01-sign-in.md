# Provision lab

Last updated: December 2026

### Provision your Azure playground lab

Prerequisite: Pro (or higher) KodeKloud subscription

Access this link: https://app.kodekloud.com/play/playgrounds/playground-azure and click `LAUNCH PLAYGROUND` to request a new Azure Playground instance. After a few seconds, you will receive your temporary Azure account like this:

![image](../../images/01-sign-in.png)

These values are different every time you start a playground, so collect them again if you start a new one. Each field has a copy button to the right of it.

### Sign in to the Azure portal

You don't need the portal to build the cluster, but it is useful for watching the cluster being created.

1. Press the open button to the right of **AZURE PORTAL**. Use an Incognito/Private browser window to avoid conflicts with any other Microsoft account you are signed in to.
1. At the sign-in box, copy the **USERNAME** and paste it there, then press Next.
1. Copy the **PASSWORD** and paste it at the password prompt.

Skip all the usage and Start a Tour stuff, unless you're interested in that.

### Collect the values for Terraform

Note these down. You will set them as environment variables in [Setting variables](./03-setting-variable.md).

1. **AZURE APP ID** - the value for `TF_VAR_ARM_CLIENT_ID`
1. **AZURE CLIENT SECRET** - the value for `TF_VAR_ARM_CLIENT_SECRET`
1. **TENANT ID** - the value for `TF_VAR_ARM_TENANT_ID`
1. **AZURE RESOURCE GROUP ID** - this contains the subscription ID. It looks like this:

    ```text
    /subscriptions/a2b28c85-1948-4263-90ca-bade2bac4df4/resourceGroups/kml_rg_main-4d5e3c08a48840da
    ```

    The part after `/subscriptions/` and before the next `/` is the value for `TF_VAR_ARM_SUBSCRIPTION_ID`, in this example `a2b28c85-1948-4263-90ca-bade2bac4df4`.

You don't need to collect the resource group name or location. Terraform looks these up for you.

Note that you cannot create new resource groups in the playground. Everything is deployed to the resource group provided.

Next: [Install softwares](./02-install-softwares.md)
