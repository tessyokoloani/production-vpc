# Troubleshooting Report: SSH Connection & IP Address Issues

## Problem Summary

After deploying the VPC, Bastion host, and App instance, SSH connections
to the Bastion were timing out. Terraform was configured with an
`admin_ip` value obtained from a browser-based "What's My IP" site, but
the connection repeatedly failed.

## Root Cause

The public IP detected by the browser was different from the IP used by
the terminal (CLI). This mismatch can occur due to: - Browser VPN
extensions\
- Secure DNS\
- Cloudflare WARP\
- Browser-level proxying

The AWS security group allowed SSH only from the incorrect browser IP,
causing all SSH attempts to be dropped.

## Diagnosis Steps

1.  Ran this command in the terminal to determine the actual public IP:

    ``` bash
    curl ifconfig.me
    ```

2.  Noticed that the terminal's IP differed from the browser's IP.

3.  Updated `terraform.tfvars`:

    ``` hcl
    admin_ip = "<correct-ip-from-ifconfig.me>"
    ```

4.  Re-ran:

    ``` bash
    terraform apply
    ```

## Resolution

After updating the security group with the correct terminal IP, SSH
access began working.

## Successful SSH Workflow

### Step 1: SSH into Bastion (public subnet)

``` bash
ssh -A -i ~/.ssh/my-key.pem ec2-user@<bastion-public-ip>
```

### Step 2: SSH into App instance (private subnet)

``` bash
ssh ec2-user@<app-private-ip>
```

## Key Takeaways

-   Always use the CLI's public IP:

    ``` bash
    curl ifconfig.me
    ```

-   Browser IPs may be unreliable due to VPNs, proxies, privacy routing.

-   Bastion host + agent forwarding allows smooth access to private EC2
    instances.
