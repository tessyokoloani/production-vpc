terraform cheat sheet


cd into the folder
terraform init

# terraform plan -out <plan name>
terraform plan -out plan.tfplan
 

Outputs:

igw_id = "igw-0e308bc3d1fa2e22a"
nat_eip = "34.203.140.66"
nat_gateway_id = "nat-003e35b53ce5c127f"
private_subnet_id = "subnet-0e3c3837986cf7407"
public_subnet_id = "subnet-03f22c25b30d9aec6"
vpc_id = "vpc-0d996b5e63e51b7ad"
plan.tfplan

#Apply the plan
terraform apply "plan.tfplan"


#When done, destroy the plan. This deletes all services created
terraform destroy

-----------------

November 24th, 2025
Terraform sample Outputs:

igw_id = "igw-0e308bc3d1fa2e22a"
nat_eip = "34.203.140.66"
nat_gateway_id = "nat-003e35b53ce5c127f"
private_subnet_id = "subnet-0e3c3837986cf7407"
public_subnet_id = "subnet-03f22c25b30d9aec6"
vpc_id = "vpc-0d996b5e63e51b7ad"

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
