#!/usr/bin/env bash
#
# This script is executed by terraform as 'data "external" "environment"'
# to retrieve information we need from the cloudshell environment
# in order to configure the cluster.
#
# Cloud Shell is already signed in to the Azure CLI, so ask it directly.
# The playground has a single resource group whose name starts with "kml".

set -eo pipefail

subscription_id=$(az account show --query id -o tsv)
resource_group_name=$(az group list --query "[?starts_with(name, 'kml')].name | [0]" -o tsv)

if [ -z "$resource_group_name" ]
then
    echo "No resource group starting with 'kml' found in subscription $subscription_id" >&2
    exit 1
fi

location=$(az group show --name "$resource_group_name" --query location -o tsv)

cat <<EOF
{
    "subscription_id": "$subscription_id",
    "resource_group_name": "$resource_group_name",
    "location": "$location"
}
EOF
