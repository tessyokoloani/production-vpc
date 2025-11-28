my cheat sheet

# Terraform: VPC + Bastion + Private App (us-east-1)

This repo creates:
- VPC: 10.0.0.0/16
- Public subnet: 10.0.1.0/24 (bastion, NAT)
- Private subnet: 10.0.2.0/24 (app server)
- Internet Gateway, NAT Gateway, route tables
- Bastion EC2 (public) and App EC2 (private)
- Security groups: bastion (SSH from admin IP), app (SSH from bastion only)

Diagram used: 

## Quick start

1. Export AWS credentials:
```bash
export AWS_ACCESS_KEY_ID=...
export AWS_SECRET_ACCESS_KEY=...
export AWS_DEFAULT_REGION=us-east-1


cd into the folder
terraform init

# terraform plan -out <plan name>
terraform plan -out plan.tfplan


#Apply the plan
terraform apply "plan.tfplan"


#When done, destroy the plan. This deletes all services created
terraform destroy

------------------------------------------------------------

#Learning commentary — mapping code ↔ architecture (short walkthrough)

aws_vpc.this — The container of all your networking. All subnets belong here.

aws_subnet.public and aws_subnet.private — physical segments mapped into us-east-1a. map_public_ip_on_launch = true for public so instances automatically get public IPs if you choose to launch them with associate_public_ip_address = true.

aws_internet_gateway.igw — the attachment to the VPC enabling internet.

aws_route_table.public + aws_route_table_association.public_assoc — ensures any instance in the public subnet follows the route out through the IGW.

aws_eip.nat_eip + aws_nat_gateway.nat — NAT gateway with an Elastic IP. NAT provides outbound-only internet for private instances.

aws_route_table.private + aws_route_table_association.private_assoc — sets private subnet default route to the NAT gateway.

aws_security_group.example_private — example starting SG; SGs are stateful and are the main way to control instance traffic.

---------------------------------------------------------------------

# Why the NAT Gateway Must Be in a Public Subnet

A NAT Gateway needs direct internet access so private subnets can make outbound requests without becoming publicly reachable.
To reach the internet, the NAT Gateway must use the Internet Gateway (IGW)—but only public subnets have a route to the IGW (0.0.0.0/0 → igw-xxxx).

Placing the NAT Gateway in a public subnet allows AWS to associate its Elastic IP with the IGW, enabling return traffic from the internet.
If placed in a private subnet, the NAT Gateway would have no route to the IGW, and would not function.

In short:
The NAT Gateway must reside in a public subnet because it needs a route to the Internet Gateway, which only public subnets have.

------------------------------------------------------------

# checklist & explanations (short)

1. **provider.tf** — connects Terraform to AWS region. `terraform init` downloads provider.
2. **variables.tf** — tweak here for different CIDRs, AZs, instance sizes, and to lock SSH access to your IP.
3. **vpc.tf** — builds the network: VPC, subnets, IGW, NAT, route tables. NAT must be in public subnet so it can use the IGW (we discussed earlier why).
4. **security_groups.tf** — Bastion SG allows SSH only from your IP; App SG allows SSH only from Bastion SG — principle of least privilege.
5. **bastion.tf** — launches the bastion host; optionally creates key-pair from local public key (if `public_key_path` given).
6. **app.tf** — launches app server in private subnet with `user_data` to install nginx.
7. **outputs.tf** — makes it easy to find IPs/IDs after apply.
8. **user_data/** — small bootstrap for the app to test connectivity.

---------------------------------------------------------------------

Edit variables.tf or pass variables at runtime:

Set admin_ip to your public IP (e.g. 1.2.3.4)

Either supply key_name (existing AWS key-pair name) OR set public_key_path to a local public key file (e.g. ~/.ssh/id_rsa.pub)

Initialize, plan, and apply:

terraform init
terraform plan -out plan.tfplan
terraform apply "plan.tfplan"

SSH to bastion:

ssh -i ~/.ssh/id_rsa ec2-user@$(terraform output -raw bastion_public_ip)

From bastion to app:

ssh ec2-user@$(terraform output -raw app_private_ip)
# or use ProxyJump:
ssh -J ec2-user@<bastion_ip> ec2-user@<app_private_ip>

## Ping 8.8.8.8 from private connection

## If it works, you're good. If it doesn't, even better - troubleshoot

## Destroy when done:

terraform destroy


